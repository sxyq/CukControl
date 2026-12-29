import Foundation
import CuktechCore

enum AutoRecordingStatus: Equatable {
    case disconnected
    case paused
    case waitingForLoad
    case recording(startedAt: Date, energyWh: Double, peakPower: Double?, idleRemainingSeconds: Int?, customTitle: String?)
}

struct LiveSessionSnapshot {
    let id: String
    let startedAt: Date
    let ports: [CaptureAccumulator]
    let peakPower: Double?
    let energyWh: Double
    let customTitle: String?
    let idleRemainingSeconds: Int?
}

/// 统一四口自动分段记录器：负责实时曲线持久化、带载自动开段、空载倒计时与跨天切段、手动切段、及重启续接。
final class AutoSessionRecorder {
    private let deviceID: String
    private var deviceName: String
    private let store: TelemetryStore

    private var paused = false
    private var connected = false
    private var activeSessionID: String?
    private var activeCapture: FourPortCapture?
    private var activeCustomTitle: String?
    private var pendingSamples: [SessionSampleRow] = []
    private var lastBatchFlushUptime: Double = 0
    private var idleSinceUptime: Double?
    private var currentSessionDay: Date?

    private var checkingResumable = false
    private var pendingResume: ResumableSessionInfo?
    private var bufferedRounds: [(snapshot: DeviceSnapshot, pollInterval: Double, preferences: ChargingPreferences)] = []
    private var idleCompactor = SessionSampleIdleCompactor()
    private var lastLivePersistedAt: [Double] = Array(repeating: 0, count: 4)
    private var lastLiveSnapshotPower: [Double] = Array(repeating: -1, count: 4)

    var onStateChanged: (() -> Void)?
    var onSessionArchived: (([CaptureArchiveSummary], Double, CaptureEndReason) -> Void)?
    var onPendingResumeChanged: ((ResumableSessionInfo?) -> Void)?

    init(deviceID: String, deviceName: String, store: TelemetryStore) {
        self.deviceID = deviceID
        self.deviceName = deviceName
        self.store = store
    }

    func updateDeviceName(_ name: String) {
        deviceName = name
    }

    func currentStatus(preferences: ChargingPreferences?) -> AutoRecordingStatus {
        guard connected else { return .disconnected }
        if paused || preferences?.autoRecordingEnabled == false { return .paused }
        guard let capture = activeCapture else { return .waitingForLoad }
        let wh = capture.ports.reduce(0.0) { $0 + $1.energyWh }
        return .recording(
            startedAt: capture.startedAt,
            energyWh: wh,
            peakPower: capture.peakPower,
            idleRemainingSeconds: idleRemainingSeconds(preferences: preferences),
            customTitle: activeCustomTitle
        )
    }

    func currentLiveSnapshot(preferences: ChargingPreferences?) -> LiveSessionSnapshot? {
        guard let id = activeSessionID, let capture = activeCapture else { return nil }
        let wh = capture.ports.reduce(0.0) { $0 + $1.energyWh }
        return LiveSessionSnapshot(
            id: id,
            startedAt: capture.startedAt,
            ports: capture.ports,
            peakPower: capture.peakPower,
            energyWh: wh,
            customTitle: activeCustomTitle,
            idleRemainingSeconds: idleRemainingSeconds(preferences: preferences)
        )
    }

    var isPaused: Bool { paused }
    var activeID: String? { activeSessionID }
    var customTitle: String? { activeCustomTitle }

    func setPaused(_ value: Bool, snapshot: DeviceSnapshot, preferences: ChargingPreferences) {
        guard paused != value else { return }
        paused = value
        if value, activeCapture != nil {
            sealCurrentSession(endedAt: Date(), reason: .automatic, firmware: snapshot.firmware, dropIfEmpty: true)
        }
        onStateChanged?()
    }

    func setCustomTitle(_ title: String?) {
        let trimmed = title?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = (trimmed?.isEmpty == true) ? nil : trimmed
        activeCustomTitle = normalized
        if let activeSessionID {
            store.renameSession(id: activeSessionID, customTitle: normalized) { _ in }
        }
        onStateChanged?()
    }

    func handleConnected(preferences: ChargingPreferences) {
        connected = true
        lastLivePersistedAt = Array(repeating: 0, count: 4)
        lastLiveSnapshotPower = Array(repeating: -1, count: 4)
        bufferedRounds.removeAll()
        onStateChanged?()

        guard preferences.autoRecordingEnabled, activeCapture == nil else { return }
        let policy = preferences.restartResumePolicy
        let maxGap: Double = policy == .alwaysNew ? 0 : 1800
        checkingResumable = true

        store.findResumableSession(deviceMac: deviceID, maxGapSeconds: maxGap) { [weak self] info in
            guard let self else { return }
            self.checkingResumable = false
            guard self.connected, self.activeCapture == nil else { return }
            guard let info else {
                self.pendingResume = nil
                self.onPendingResumeChanged?(nil)
                self.drainBufferedRounds()
                return
            }
            switch policy {
            case .alwaysNew:
                self.archiveOrphanedSession(info)
                self.drainBufferedRounds()
            case .autoResume:
                self.resolveResumable(info, resume: true, currentScene: nil, cables: preferences.cableLabels)
            case .ask:
                self.pendingResume = info
                self.onPendingResumeChanged?(info)
            }
        }
    }

    func resolvePendingResume(resume: Bool, currentSnapshot: DeviceSnapshot, preferences: ChargingPreferences) {
        guard let info = pendingResume else { return }
        pendingResume = nil
        onPendingResumeChanged?(nil)
        resolveResumable(info, resume: resume, currentScene: currentSnapshot.sceneMode, cables: preferences.cableLabels)
    }

    private func resolveResumable(_ info: ResumableSessionInfo, resume: Bool, currentScene: Int?, cables: [Int: String]?) {
        if resume {
            store.reopenSession(id: info.id) { [weak self] result in
                guard let self else { return }
                switch result {
                case .success(let records):
                    let nowUptime = PowerHistory.now
                    var capture = FourPortCapture(resuming: records, uptimeNow: nowUptime, sceneMode: currentScene, cableLabels: cables)
                    if let first = records.first, first.startedAt > Date() {
                        capture = FourPortCapture(startedAt: Date(), uptime: nowUptime, sceneMode: currentScene ?? 0, cableLabels: cables)
                    }
                    self.activeSessionID = info.id
                    self.activeCapture = capture
                    self.activeCustomTitle = info.customTitle
                    self.currentSessionDay = Calendar.current.startOfDay(for: info.startedAt)
                    self.idleSinceUptime = nil
                    self.idleCompactor.reset()
                    self.lastBatchFlushUptime = nowUptime
                    self.drainBufferedRounds()
                    self.onStateChanged?()
                case .failure:
                    self.drainBufferedRounds()
                }
            }
        } else {
            archiveOrphanedSession(info)
            drainBufferedRounds()
        }
    }

    private func archiveOrphanedSession(_ info: ResumableSessionInfo) {
        store.loadGroup(info.id) { [weak self] result in
            guard let self else { return }
            let records = (try? result.get()) ?? []
            let ports = records.map {
                SessionPortSnapshot(
                    portIndex: $0.portIndex,
                    portName: $0.portName,
                    energyWh: $0.stats.energyWh,
                    sampleCount: $0.stats.sampleCount,
                    peakPower: $0.stats.peakPower,
                    cableLabel: $0.cableLabel,
                    protocolLabel: $0.protocolLabel
                )
            }
            let groupPeak = records.compactMap(\.groupPeakPower).max()
            let groupSec = records.compactMap(\.groupEffectiveSeconds).max()
            self.store.archiveSession(
                id: info.id,
                endedAt: info.endedAt,
                reason: .disconnected,
                groupPeakPower: groupPeak,
                groupEffectiveSeconds: groupSec,
                ports: ports,
                samples: [],
                dropIfEmpty: true
            ) { [weak self] result in
                if let summaries = try? result.get(), !summaries.isEmpty {
                    let wh = ports.reduce(0.0) { $0 + $1.energyWh }
                    self?.onSessionArchived?(summaries, wh, .disconnected)
                }
            }
        }
    }

    private func drainBufferedRounds() {
        let rounds = bufferedRounds
        bufferedRounds.removeAll()
        for item in rounds {
            processIngest(snapshot: item.snapshot, pollInterval: item.pollInterval, preferences: item.preferences)
        }
    }

    func ingest(snapshot: DeviceSnapshot, pollInterval: Double, preferences: ChargingPreferences) {
        persistLiveSamplesIfNeeded(snapshot: snapshot, pollInterval: pollInterval)

        guard snapshot.connected else {
            handleDisconnect(firmware: snapshot.firmware)
            return
        }
        connected = true

        guard !paused, preferences.autoRecordingEnabled else {
            if activeCapture != nil {
                sealCurrentSession(endedAt: Date(), reason: .automatic, firmware: snapshot.firmware, dropIfEmpty: true)
            }
            return
        }

        if checkingResumable || pendingResume != nil {
            if bufferedRounds.count < 120 {
                bufferedRounds.append((snapshot, pollInterval, preferences))
            }
            return
        }

        processIngest(snapshot: snapshot, pollInterval: pollInterval, preferences: preferences)
    }

    private func processIngest(snapshot: DeviceSnapshot, pollInterval: Double, preferences: ChargingPreferences) {
        let hasActiveOutput = snapshot.ports.contains {
            $0.enabled && $0.hasData && !$0.idle && $0.watts > 0.05 && !snapshot.isMergedPassenger($0)
        }
        let maxInterval = max(2.0, pollInterval * 1.5)
        let nowWall = Date()
        let nowUptime = snapshot.ports.compactMap(\.sampledUptime).max() ?? PowerHistory.now

        if let dayStart = currentSessionDay, activeCapture != nil {
            let todayStart = Calendar.current.startOfDay(for: nowWall)
            if todayStart > dayStart {
                sealCurrentSession(endedAt: todayStart.addingTimeInterval(-1), reason: .automatic,
                                   firmware: snapshot.firmware, dropIfEmpty: true)
            }
        }

        if activeCapture == nil {
            guard hasActiveOutput else { return }
            startNewSession(snapshot: snapshot, preferences: preferences)
        }

        guard var capture = activeCapture, let sessionID = activeSessionID else { return }
        capture.updateSceneAndCables(sceneMode: snapshot.sceneMode, cableLabels: preferences.cableLabels)
        let added = capture.recordRound(snapshot, maximumInterval: maxInterval)
        activeCapture = capture

        for (portIndex, sample) in added {
            idleCompactor.push(SessionSampleRow(
                portIndex: portIndex,
                ts: capture.startedAt.timeIntervalSince1970 + sample.t,
                voltage: sample.voltage,
                current: sample.current,
                power: sample.power,
                live: sample.live,
                state: sample.state,
                sharedPassenger: sample.sharedPassenger == true,
                maximumInterval: sample.maximumInterval
            ), into: &pendingSamples)
        }

        if hasActiveOutput {
            idleSinceUptime = nil
        } else if idleSinceUptime == nil {
            idleSinceUptime = nowUptime
        }

        let splitTimeout = Double(max(1, preferences.autoSplitIdleMinutes) * 60)
        if let idleStart = idleSinceUptime, nowUptime - idleStart >= splitTimeout {
            sealCurrentSession(endedAt: nowWall, reason: .noLoad, firmware: snapshot.firmware, dropIfEmpty: true)
            onStateChanged?()
            return
        }

        if nowUptime - lastBatchFlushUptime >= 6.0 || pendingSamples.count >= 48 {
            flushBatch(id: sessionID, capture: capture, snapshot: snapshot, preferences: preferences)
            lastBatchFlushUptime = nowUptime
        }
        onStateChanged?()
    }

    private func startNewSession(snapshot: DeviceSnapshot, preferences: ChargingPreferences) {
        let first = snapshot.ports.filter {
            $0.enabled && $0.hasData && !$0.idle && $0.watts > 0.05 && !snapshot.isMergedPassenger($0)
        }.min { ($0.sampledUptime ?? .infinity) < ($1.sampledUptime ?? .infinity) }
        let start = first?.sampledAt ?? Date()
        let uptime = first?.sampledUptime ?? PowerHistory.now
        let id = UUID().uuidString
        let capture = FourPortCapture(
            startedAt: start,
            uptime: uptime,
            sceneMode: snapshot.sceneMode,
            cableLabels: preferences.cableLabels
        )
        activeSessionID = id
        activeCapture = capture
        activeCustomTitle = nil
        pendingSamples.removeAll()
        idleCompactor.reset()
        idleSinceUptime = nil
        currentSessionDay = Calendar.current.startOfDay(for: start)
        lastBatchFlushUptime = uptime

        let ports = makePortSnapshots(capture: capture, cables: preferences.cableLabels)
        store.createSession(
            id: id,
            deviceMac: deviceID,
            deviceName: deviceName,
            startedAt: start,
            firmware: snapshot.firmware,
            sceneMode: snapshot.sceneMode,
            ports: ports
        )
    }

    private func flushBatch(id: String, capture: FourPortCapture, snapshot: DeviceSnapshot, preferences: ChargingPreferences) {
        let batch = pendingSamples
        pendingSamples.removeAll()
        let end = capture.startedAt.addingTimeInterval(max(0, capture.lastGood - capture.startedUptime))
        let ports = makePortSnapshots(capture: capture, cables: preferences.cableLabels)
        store.appendSessionBatch(
            id: id,
            endedAt: end,
            sceneMode: snapshot.sceneMode,
            firmware: snapshot.firmware,
            groupPeakPower: capture.peakPower,
            groupEffectiveSeconds: capture.currentEffectiveSeconds,
            ports: ports,
            samples: batch
        )
    }

    func splitNow(snapshot: DeviceSnapshot, preferences: ChargingPreferences) {
        guard activeCapture != nil else { return }
        sealCurrentSession(endedAt: Date(), reason: .stopped, firmware: snapshot.firmware, dropIfEmpty: false)
        let hasActiveOutput = snapshot.connected && !paused && preferences.autoRecordingEnabled && snapshot.ports.contains {
            $0.enabled && $0.hasData && !$0.idle && $0.watts > 0.05 && !snapshot.isMergedPassenger($0)
        }
        if hasActiveOutput {
            startNewSession(snapshot: snapshot, preferences: preferences)
            processIngest(snapshot: snapshot, pollInterval: 2.0, preferences: preferences)
        }
        onStateChanged?()
    }

    func handleDisconnect(firmware: String? = nil) {
        connected = false
        checkingResumable = false
        if pendingResume != nil {
            pendingResume = nil
            bufferedRounds.removeAll()
            onPendingResumeChanged?(nil)
        }
        if let id = activeSessionID, let capture = activeCapture {
            idleCompactor.flush(into: &pendingSamples)
            let batch = pendingSamples
            pendingSamples.removeAll()
            let end = capture.startedAt.addingTimeInterval(max(0, capture.lastGood - capture.startedUptime))
            let ports = makePortSnapshots(capture: capture, cables: nil)
            // 保留 status = 'active' 以便断连/重启重连时可选继续上一段。
            store.appendSessionBatch(
                id: id,
                endedAt: end,
                sceneMode: nil,
                firmware: firmware,
                groupPeakPower: capture.peakPower,
                groupEffectiveSeconds: capture.currentEffectiveSeconds,
                ports: ports,
                samples: batch
            )
            activeSessionID = nil
            activeCapture = nil
            activeCustomTitle = nil
            idleSinceUptime = nil
            currentSessionDay = nil
            idleCompactor.reset()
        }
        store.flushLiveSamplesAsync()
        onStateChanged?()
    }

    private func sealCurrentSession(endedAt: Date, reason: CaptureEndReason, firmware: String?, dropIfEmpty: Bool) {
        guard let id = activeSessionID, let capture = activeCapture else { return }
        idleCompactor.flush(into: &pendingSamples)
        let batch = pendingSamples
        pendingSamples.removeAll()
        let ports = makePortSnapshots(capture: capture, cables: nil)
        let wh = ports.reduce(0.0) { $0 + $1.energyWh }
        let peak = capture.peakPower
        let effSec = capture.currentEffectiveSeconds

        activeSessionID = nil
        activeCapture = nil
        activeCustomTitle = nil
        idleSinceUptime = nil
        currentSessionDay = nil
        idleCompactor.reset()

        store.archiveSession(
            id: id,
            endedAt: endedAt,
            reason: reason,
            groupPeakPower: peak,
            groupEffectiveSeconds: effSec,
            ports: ports,
            samples: batch,
            dropIfEmpty: dropIfEmpty
        ) { [weak self] result in
            if let summaries = try? result.get(), !summaries.isEmpty {
                self?.onSessionArchived?(summaries, wh, reason)
            }
        }
    }

    private func makePortSnapshots(capture: FourPortCapture, cables: [Int: String]?) -> [SessionPortSnapshot] {
        (0..<4).map { idx in
            let portIndex = idx + 1
            let acc = capture.ports[idx]
            let label = cables?[portIndex]?.trimmingCharacters(in: .whitespacesAndNewlines)
            return SessionPortSnapshot(
                portIndex: portIndex,
                portName: PortData.portName(portIndex),
                energyWh: acc.outputEnergyWh,
                sampleCount: acc.sampleCount,
                peakPower: acc.peakPower,
                cableLabel: (label?.isEmpty == true) ? nil : label,
                protocolLabel: capture.formattedProtocolLabel(for: idx)
            )
        }
    }

    private func idleRemainingSeconds(preferences: ChargingPreferences?) -> Int? {
        guard let idleSinceUptime, let preferences else { return nil }
        let timeout = Double(max(1, preferences.autoSplitIdleMinutes) * 60)
        let remaining = Int(ceil(max(0, timeout - (PowerHistory.now - idleSinceUptime))))
        return remaining
    }

    private func persistLiveSamplesIfNeeded(snapshot: DeviceSnapshot, pollInterval: Double) {
        guard snapshot.connected else { return }
        let mergedOwner = snapshot.mergedOwner
        var rows: [PersistedLiveSample] = []
        rows.reserveCapacity(4)
        for slot in snapshot.ports {
            let idx = slot.zeroBasedIndex
            guard slot.hasData, let tsDate = slot.sampledAt else { continue }
            let ts = tsDate.timeIntervalSince1970
            let power = slot.watts
            let passenger = snapshot.isMergedPassenger(slot)
            let isIdleZero = !slot.enabled || slot.idle || power <= 0.05
            let changed = abs(power - lastLiveSnapshotPower[idx]) >= 0.05
            let elapsed = ts - lastLivePersistedAt[idx]
            guard !isIdleZero || changed || elapsed >= 15 else { continue }
            lastLivePersistedAt[idx] = ts
            lastLiveSnapshotPower[idx] = power
            let owner: Int? = (slot.index >= 3 && snapshot.pairMerged) ? mergedOwner : nil
            rows.append(PersistedLiveSample(
                deviceMac: deviceID,
                portIndex: slot.index,
                ts: ts,
                voltage: slot.voltage,
                current: slot.current,
                power: power,
                live: !isIdleZero && !passenger,
                state: slot.state,
                sharedOwner: owner,
                isSharedPassenger: passenger,
                maximumInterval: isIdleZero ? 22.0 : max(pollInterval * 2.5 + 2.0, 6.0)
            ))
        }
        if !rows.isEmpty {
            store.recordLiveSamples(rows)
        }
    }
}
