import AppKit
import Combine
import CuktechCore
import CuktechBle

struct DeviceChoice: Identifiable {
    let profile: DeviceProfile
    let connected: Bool
    var id: String { profile.id }
    var status: String { connected ? "已连接" : profile.enabled ? "未连接" : "已停用" }
}

final class TrayDevice {
    var profile: DeviceProfile
    var session: DeviceSession?
    var connection: Task<Void, Never>?
    var retiring: Task<Void, Never>?
    var snapshot = DeviceSnapshot()
    var history: PowerHistory
    var busy = false
    var error: String?
    var portFeedback: String?
    var captureID: UUID?
    var capturePort: Int?
    var captureStatsByPort: [CaptureAccumulator]?
    var capturePeakPower: Double?
    var captureStartedAt: Date?
    var automaticCapture: FourPortCapture?
    var lowPower: (since: Double, notified: Bool)?

    init(_ profile: DeviceProfile) {
        self.profile = profile
        history = PowerHistory(deviceID: profile.id)
    }
}

extension TrayController {
    var activeDevice: TrayDevice? { settings.selectedDevice.flatMap { devices[$0] } }

    func saveSettings(_ change: (inout AppSettings) -> Void) throws {
        var updated = settings
        change(&updated)
        try updated.save()
        settings = updated
    }

    func loadDevices() {
        for profile in settings.devices {
            let device = TrayDevice(profile)
            devices[profile.id] = device
            boot(device)
        }
        if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }
        showSelection()
    }

    func selectDevice(_ id: String) {
        guard devices[id] != nil, settings.selectedDevice != id else { return }
        do {
            try saveSettings { $0.selectedDevice = id }
            showSelection()
        } catch {
            panel.model.error = "保存选定设备失败：\(error.localizedDescription)"
        }
    }

    func toggleActiveDevice() {
        guard let device = activeDevice else { return }
        var profile = device.profile
        profile.enabled.toggle()
        do {
            try storeProfile(profile, select: false)
            device.profile = profile
            if profile.enabled { boot(device) } else { stop(device) }
            showSelection()
        } catch {
            panel.model.error = "保存设备状态失败：\(error.localizedDescription)"
        }
    }

    @objc func renameActiveDevice() {
        guard let device = activeDevice else { return }
        panel.close()
        let alert = NSAlert()
        alert.messageText = "改名 · \(device.profile.shortLabel)"
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = device.profile.name
        field.placeholderString = "留空使用产品名"
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: "保存")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        var profile = device.profile
        profile.name = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        do {
            try storeProfile(profile, select: false)
            device.profile = profile
            updateSettingsConnection(device)
            showSelection()
        } catch {
            panel.model.error = "保存设备名称失败：\(error.localizedDescription)"
        }
    }

    @objc func forgetActiveDevice() {
        guard let device = activeDevice else { return }
        let id = device.profile.id
        panel.close()
        let alert = NSAlert()
        alert.messageText = "忘记 \(device.profile.shortLabel)？"
        alert.informativeText = "删除本机的配对凭据和这台设备的 Mac 定时规则。已保存的采集报告保留。"
        alert.addButton(withTitle: "取消")
        alert.addButton(withTitle: "忘记")
        guard alert.runModal() == .alertSecondButtonReturn else { return }
        do {
            try saveSettings {
                $0.devices.removeAll { $0.id == id }
                $0.clockRules.removeAll { $0.device == id }
                $0.selectedDevice = $0.devices.first?.id
                if $0.devices.isEmpty {
                    $0.mac = ""
                    $0.tokenHex = ""
                    $0.peripheralId = nil
                }
            }
            schedule.didForgetDevice(id)
            SettingsController.shared.detachDevice(id)
            stop(device)
            devices[id] = nil
            showSelection()
        } catch {
            panel.model.error = "忘记设备失败：\(error.localizedDescription)"
        }
    }

    func showWizardIfNeeded() {
        if settings.devices.isEmpty { showWizard(for: nil) }
    }

    func showWizard(for target: TrayDevice?) {
        let profile = target?.profile
        WizardController.show(target: profile) { [weak self] incoming in
            guard let self else { return }
            let existing = self.devices[incoming.id]
            var updated = incoming
            if let existing {
                updated.enabled = existing.profile.enabled
                updated.name = existing.profile.name
                updated.peripheralId = existing.profile.peripheralId
                updated.charging = existing.profile.charging
            }
            try self.storeProfile(updated, select: true)
            let device = existing ?? TrayDevice(updated)
            self.stop(device)
            device.profile = updated
            self.devices[updated.id] = device
            self.boot(device)
            self.showSelection()
        }
    }

    private func storeProfile(_ profile: DeviceProfile, select: Bool) throws {
        try saveSettings {
            if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {
                $0.devices[index] = profile
            } else {
                $0.devices.append(profile)
            }
            if select { $0.selectedDevice = profile.id }
        }
    }

    func setChargingPreferences(_ id: String, _ preferences: ChargingPreferences) throws {
        guard let device = devices[id] else { return }
        var profile = device.profile
        let old = profile.charging
        profile.charging = preferences
        try storeProfile(profile, select: false)
        device.profile = profile
        if !preferences.automaticSummary { finishAutomaticCapture(device) }
        if old?.lowWatts != preferences.lowWatts || old?.lowSeconds != preferences.lowSeconds || !preferences.notifyLowPower {
            device.lowPower = nil
        }
        if old?.aliases != preferences.aliases || old?.cableLabels != preferences.cableLabels { publishChoices() }
    }

    private func boot(_ device: TrayDevice) {
        let profile = device.profile
        guard profile.enabled, let mac = profile.macBytes, let token = profile.tokenBytes else {
            device.snapshot.status = profile.enabled ? "配对凭据无效" : "已停用"
            return
        }
        device.snapshot.status = "正在连接…"
        device.error = nil
        let known = profile.peripheralId.flatMap(UUID.init(uuidString:))
        let session = DeviceSession(deviceID: profile.id, mac: mac, token: token, knownPeripheral: known)
        let poll = settings.pollInterval, log = self.log, retiring = device.retiring
        device.session = session
        device.connection = Task { @MainActor [weak self, weak device, session] in
            await retiring?.value
            guard !Task.isCancelled, device?.session === session else { return }
            await session.setSnapshotHandler { [weak self, weak device, weak session] snap in
                DispatchQueue.main.async {
                    guard let self, let device, let session, device.session === session else { return }
                    self.apply(snap, to: device)
                }
            }
            await session.setPortHistoryHandler { [weak device, weak session] event in
                DispatchQueue.main.async {
                    guard let device, let session, device.session === session else { return }
                    device.history.record(event)
                }
            }
            await session.setPeripheralHandler { [weak self, weak device, weak session] uuid in
                DispatchQueue.main.async {
                    guard let self, let device, let session, device.session === session else { return }
                    var profile = device.profile
                    profile.peripheralId = uuid.uuidString
                    do {
                        try self.storeProfile(profile, select: false)
                        device.profile = profile
                    } catch {
                        log.write("[tray] 保存蓝牙标识失败：\(error)")
                    }
                }
            }
            await session.setPollInterval(poll)
            await session.setLogHandler { line in log.write("[ble] \(line)") }
            await session.start()
        }
        updateSettingsConnection(device)
    }

    func stop(_ device: TrayDevice) {
        finishAutomaticCapture(device)
        device.lowPower = nil
        if let session = device.session {
            device.session = nil
            let connection = device.connection
            connection?.cancel()
            device.connection = nil
            let retiring = device.retiring
            device.retiring = Task {
                await retiring?.value
                await session.stop()
                await connection?.value
            }
        }
        device.snapshot = DeviceSnapshot()
        device.snapshot.status = device.profile.enabled ? "未连接" : "已停用"
        device.busy = false
        device.error = nil
        device.portFeedback = nil
        updateSettingsConnection(device)
    }

    func apply(_ snap: DeviceSnapshot, to device: TrayDevice) {
        let old = device.snapshot
        guard old != snap else { return }
        device.snapshot = snap
        if let options = device.profile.charging {
            if options.automaticSummary && device.captureID == nil { recordAutomaticCapture(device, previous: old) }
            if options.anyNotification { observeCharging(device, previous: old, options: options) }
        }
        if old.connected != snap.connected {
            log.write("[ble-state] connected=\(snap.connected)")
            if !old.connected && snap.connected && device === activeDevice {
                panel.model.recordConnectionSuccess()
            }
            publishChoices()
            updateSettingsConnection(device)
            schedule.step()
        }
        if old.measuredTotalWatts != snap.measuredTotalWatts || old.connected != snap.connected { updateTitle() }
        if device === activeDevice {
            if old.headline != snap.headline || old.status != snap.status ||
                old.connected != snap.connected || old.error != snap.error {
                refreshMenuStatus()
            }
            if panel.model.hasVisiblePanel { panel.model.refreshSnapshot() }
        }
    }

    private func publishChoices() {
        panel.model.devices = settings.devices.compactMap { profile in
            devices[profile.id].map { DeviceChoice(profile: $0.profile, connected: $0.snapshot.connected) }
        }
    }

    private func showSelection() {
        let model = panel.model, device = activeDevice
        if device !== model.device { model.selectedPort = nil }
        model.device = device
        model.deviceAddress = device?.profile.id ?? ""
        model.snapshot = device?.snapshot ?? DeviceSnapshot()
        model.error = device?.error
        model.portFeedback = device?.portFeedback
        model.busy = device?.busy ?? false
        model.captureStartedAt = device?.captureStartedAt
        model.capturePort = device?.capturePort
        publishChoices()
        updateTitle()
        refreshMenuStatus()
    }

    private func updateSettingsConnection(_ device: TrayDevice) {
        SettingsController.shared.updateConnection(device)
    }

    func setPort(_ index: Int, _ enabled: Bool) {
        let port = panel.model.displayPortName(index + 1)
        control(pending: "\(port) · 等待设备确认…", confirmed: "\(port) · 设备已确认\(enabled ? "开启" : "关闭")") {
            try await $0.setPortEnabled(index, enabled)
        }
    }

    func setScene(_ mode: Int) {
        control { try await $0.setSceneMode(mode) }
    }

    private func control(pending: String? = nil, confirmed: String? = nil,
                         _ command: @escaping (DeviceSession) async throws -> Void) {
        guard let device = activeDevice, let session = device.session,
              device.snapshot.connected, !device.busy else { return }
        device.busy = true
        device.error = nil
        device.portFeedback = pending
        panel.model.busy = true
        panel.model.error = nil
        panel.model.portFeedback = pending
        Task { @MainActor in
            do {
                try await command(session)
                let snap = await session.snapshot
                guard device.session === session else { return }
                apply(snap, to: device)
                device.portFeedback = confirmed
            } catch {
                guard device.session === session else { return }
                device.portFeedback = nil
                device.error = String(describing: error)
                log.write("[panel] \(error)")
            }
            guard device.session === session else { return }
            device.busy = false
            if device === activeDevice {
                panel.model.error = device.error
                panel.model.portFeedback = device.portFeedback
                panel.model.busy = false
            }
        }
    }

    func startCapture(_ port: Int) {
        guard let device = activeDevice, let session = device.session,
              device.captureID == nil, device.snapshot.connected else { return }
        let id = UUID()
        let profile = device.profile
        device.captureID = id
        device.capturePort = nil
        device.captureStatsByPort = Array(repeating: CaptureAccumulator(), count: 4)
        device.capturePeakPower = nil
        device.captureStartedAt = nil
        publishCapture(device)

        Task { @MainActor [weak self, weak device, session] in
            guard let owner = self, let captureDevice = device else { return }
            let started = await session.startCapture(port: port, cableLabels: profile.charging?.cableLabels, onUpdate: { [weak self, weak device] stats, peak in
                Task { @MainActor in
                    guard let self, let device, device.captureID == id else { return }
                    if self.panel.model.hasVisiblePanel, device === self.activeDevice,
                       device.captureStatsByPort?.map(\.sampleCount) != stats.map(\.sampleCount) {
                        self.panel.model.objectWillChange.send()
                    }
                    device.captureStatsByPort = stats
                    device.capturePeakPower = peak
                }
            }, onFinish: { [weak self, weak device] results in
                let finish = Task { @MainActor [weak self, weak device] in
                    guard let self else { return }
                    let records = self.archive(results, for: profile)
                    guard let device, device.captureID == id else { return }
                    self.clearCapture(device, id: id)
                    if device === self.activeDevice, let focused = records.first(where: { $0.portIndex == port }),
                       self.panel.model.popoverVisible || CaptureResultController.shared.isVisible {
                        self.panel.close()
                        CaptureResultController.shared.show(focused, records: records, model: self.panel.model)
                    }
                }
                await finish.value
            })
            guard captureDevice.captureID == id else {
                if started != nil { await session.stopCapture() }
                return
            }
            guard captureDevice.session === session else {
                if started != nil { await session.stopCapture() }
                owner.clearCapture(captureDevice, id: id)
                return
            }
            if let started {
                owner.finishAutomaticCapture(captureDevice)
                captureDevice.capturePort = port
                captureDevice.captureStartedAt = started
                owner.publishCapture(captureDevice)
            } else {
                captureDevice.error = "未开始采集：设备未连接"
                if captureDevice === owner.activeDevice { owner.panel.model.error = captureDevice.error }
                owner.clearCapture(captureDevice, id: id)
            }
        }
    }

    private func clearCapture(_ device: TrayDevice, id: UUID) {
        guard device.captureID == id else { return }
        device.captureID = nil
        device.capturePort = nil
        device.captureStatsByPort = nil
        device.capturePeakPower = nil
        device.captureStartedAt = nil
        publishCapture(device)
    }

    private func publishCapture(_ device: TrayDevice) {
        guard device === activeDevice else { return }
        panel.model.captureStartedAt = device.captureStartedAt
        panel.model.capturePort = device.capturePort
    }

    private func recordAutomaticCapture(_ device: TrayDevice, previous: DeviceSnapshot) {
        let snap = device.snapshot
        guard snap.connected else { finishAutomaticCapture(device); return }
        if device.automaticCapture == nil {
            let first = snap.ports.filter {
                $0.enabled && $0.hasData && !$0.idle && $0.watts > 0 && !snap.isMergedPassenger($0) &&
                    $0.sampledUptime != previous.ports[$0.zeroBasedIndex].sampledUptime
            }.min { ($0.sampledUptime ?? .infinity) < ($1.sampledUptime ?? .infinity) }
            guard let date = first?.sampledAt, let uptime = first?.sampledUptime else { return }
            device.automaticCapture = FourPortCapture(startedAt: date, uptime: uptime,
                                                       sceneMode: snap.sceneMode, cableLabels: device.profile.charging?.cableLabels)
        }
        device.automaticCapture?.record(snap, maximumInterval: settings.pollInterval * 1.5)
        if device.automaticCapture != nil && snap.missingActiveNegotiationMask != 0,
           let session = device.session {
            Task { await session.readActiveNegotiations(cooldown: 10) }
        }
        if let capture = device.automaticCapture, capture.lastGood - capture.lastActive >= 30 {
            finishAutomaticCapture(device)
        }
    }

    private func finishAutomaticCapture(_ device: TrayDevice) {
        guard let capture = device.automaticCapture else { return }
        device.automaticCapture = nil
        let end = capture.startedAt.addingTimeInterval(capture.lastGood - capture.startedUptime)
        archive(capture.results(endedAt: end, reason: .automatic, firmware: device.snapshot.firmware), for: device.profile)
    }

    @discardableResult
    private func archive(_ results: [CaptureResult], for profile: DeviceProfile) -> [CaptureResult] {
        let records = results.map { result in
            var record = result
            record.deviceAddress = profile.mac
            record.deviceName = profile.name
            return record
        }
        panel.model.saveCaptures(records) { [weak self] in
            guard let self, let device = self.devices[profile.id], device.profile.charging?.notifyCapture == true else { return }
            let energy = records.reduce(0) { $0 + $1.stats.energyWh }
            let title = records.first?.reason == .automatic ? "自动充电摘要已保存" : "四口采集已完成"
            self.notify(device, "\(title) · \(String(format: "%.2f Wh", energy))")
        }
        return records
    }
}
