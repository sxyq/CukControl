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
    let recorder: AutoSessionRecorder
    var busy = false
    var error: String?
    var portFeedback: String?
    var lowPower: (since: Double, notified: Bool)?

    init(_ profile: DeviceProfile, telemetryStore: TelemetryStore) {
        self.profile = profile
        self.history = PowerHistory(deviceID: profile.id)
        self.recorder = AutoSessionRecorder(deviceID: profile.id, deviceName: profile.displayName, store: telemetryStore)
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
            let device = TrayDevice(profile, telemetryStore: panel.model.telemetryStore)
            wireRecorder(for: device)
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
            device.recorder.updateDeviceName(profile.displayName)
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
            let device = existing ?? TrayDevice(updated, telemetryStore: self.panel.model.telemetryStore)
            if existing == nil { self.wireRecorder(for: device) }
            self.stop(device)
            device.profile = updated
            device.recorder.updateDeviceName(updated.displayName)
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
        if old?.lowWatts != preferences.lowWatts || old?.lowSeconds != preferences.lowSeconds || !preferences.notifyLowPower {
            device.lowPower = nil
        }
        if old?.autoRecordingEnabled != preferences.autoRecordingEnabled ||
            old?.autoSplitIdleMinutes != preferences.autoSplitIdleMinutes {
            if !preferences.autoRecordingEnabled {
                device.recorder.ingest(snapshot: device.snapshot, pollInterval: settings.pollInterval, preferences: preferences)
            }
            if device === activeDevice { publishRecordingState(device) }
        }
        if old?.aliases != preferences.aliases || old?.cableLabels != preferences.cableLabels { publishChoices() }
    }

    private func wireRecorder(for device: TrayDevice) {
        device.recorder.onStateChanged = { [weak self, weak device] in
            guard let self, let device, device === self.activeDevice else { return }
            self.publishRecordingState(device)
        }
        device.recorder.onPendingResumeChanged = { [weak self, weak device] info in
            guard let self, let device, device === self.activeDevice else { return }
            self.panel.model.resumableSession = info
        }
        device.recorder.onSessionArchived = { [weak self, weak device] summaries, energy, reason in
            guard let self, let device, !summaries.isEmpty else { return }
            let ids = Set(summaries.map(\.id))
            self.panel.model.archiveSummaries = summaries + self.panel.model.archiveSummaries.filter { !ids.contains($0.id) }
            if device.profile.charging?.notifyCapture == true {
                let label = reason == .stopped ? "充电分段已切分保存" : "充电分段摘要已保存"
                self.notify(device, "\(label) · \(String(format: "%.2f Wh", energy))")
            }
        }
    }

    private func publishRecordingState(_ device: TrayDevice) {
        let prefs = device.profile.charging ?? ChargingPreferences()
        panel.model.recordingStatus = device.recorder.currentStatus(preferences: prefs)
        panel.model.activeSession = device.recorder.currentLiveSnapshot(preferences: prefs)
    }

    private func boot(_ device: TrayDevice) {
        let profile = device.profile
        if device.history.count == 0 {
            let since = Date().addingTimeInterval(-PowerHistory.retentionSeconds)
            let store = panel.model.telemetryStore
            let id = profile.id
            store.loadRecentLiveSamples(deviceMac: id, since: since) { [weak self, weak device] rows in
                guard let self, let device, !rows.isEmpty, device.history.count == 0 else { return }
                let nowWall = Date().timeIntervalSince1970
                let nowMonotonic = PowerHistory.now
                let sessionID = UUID()
                var lastWallByPort: [Int: Double] = [:]
                for row in rows {
                    let age = max(0, nowWall - row.ts)
                    guard age <= PowerHistory.retentionSeconds else { continue }
                    let monotonic = nowMonotonic - age
                    let wall = Date(timeIntervalSince1970: row.ts)
                    if let prevTs = lastWallByPort[row.portIndex] {
                        let maxGap = (row.maximumInterval ?? PowerHistory.maximumSampleGap) * 1.5
                        if row.ts - prevTs > maxGap {
                            let breakAge = max(0, nowWall - (prevTs + 1))
                            device.history.record(.disconnected(PortHistoryBoundary(
                                deviceID: id, portIndex: row.portIndex, sessionID: sessionID,
                                wallTime: Date(timeIntervalSince1970: prevTs + 1),
                                monotonicTime: nowMonotonic - breakAge
                            )))
                        }
                    }
                    lastWallByPort[row.portIndex] = row.ts
                    let data = PortData(state: row.state ?? (row.live ? 1 : 0), code: 0,
                                        current: row.current, voltage: row.voltage)
                    let sample = PortHistorySample(
                        deviceID: id,
                        portIndex: row.portIndex,
                        sessionID: sessionID,
                        wallTime: wall,
                        monotonicTime: monotonic,
                        source: .poll,
                        data: data,
                        sharedOwner: row.sharedOwner,
                        isSharedPassenger: row.isSharedPassenger,
                        maximumInterval: row.maximumInterval
                    )
                    device.history.record(.measured(sample))
                }
                if device === self.activeDevice {
                    self.panel.model.refreshSnapshot()
                }
                self.log.write("[history] 从数据库恢复 \(rows.count) 条近期采样")
            }
        }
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
        device.recorder.handleDisconnect(firmware: device.snapshot.firmware)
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
        let prefs = device.profile.charging ?? ChargingPreferences()
        if old.connected != snap.connected {
            log.write("[ble-state] connected=\(snap.connected)")
            if !old.connected && snap.connected {
                device.recorder.handleConnected(preferences: prefs)
                if device === activeDevice { panel.model.recordConnectionSuccess() }
            } else if old.connected && !snap.connected {
                device.recorder.handleDisconnect(firmware: snap.firmware)
            }
            publishChoices()
            updateSettingsConnection(device)
            schedule.step()
        }
        device.recorder.ingest(snapshot: snap, pollInterval: settings.pollInterval, preferences: prefs)
        if prefs.anyNotification { observeCharging(device, previous: old, options: prefs) }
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
        if let device {
            publishRecordingState(device)
        } else {
            model.recordingStatus = .disconnected
            model.activeSession = nil
        }
        model.resumableSession = nil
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

    func splitActiveSession() {
        guard let device = activeDevice else { return }
        let prefs = device.profile.charging ?? ChargingPreferences()
        device.recorder.splitNow(snapshot: device.snapshot, preferences: prefs)
    }

    func toggleAutoRecordingPaused() {
        guard let device = activeDevice else { return }
        let prefs = device.profile.charging ?? ChargingPreferences()
        device.recorder.setPaused(!device.recorder.isPaused, snapshot: device.snapshot, preferences: prefs)
    }

    func renameActiveSession() {
        guard let device = activeDevice else { return }
        let alert = NSAlert()
        alert.messageText = "备注当前分段名称"
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = device.recorder.customTitle ?? ""
        field.placeholderString = "例如：MacBook 快充（留空恢复时间段）"
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: "保存")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        device.recorder.setCustomTitle(field.stringValue)
    }

    func resolveResumableSession(resume: Bool) {
        guard let device = activeDevice else { return }
        let prefs = device.profile.charging ?? ChargingPreferences()
        device.recorder.resolvePendingResume(resume: resume, currentSnapshot: device.snapshot, preferences: prefs)
    }
}
