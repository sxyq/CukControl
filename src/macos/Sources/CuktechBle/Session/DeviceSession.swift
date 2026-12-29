#if canImport(CoreBluetooth)
import Foundation
import CuktechCore

/// 把「扫广播 → 连接 → 认证 → 定时读四路端口」串起来。
/// 界面只跟它打交道；断线自动重连：
/// 连不上（设备不在范围）快速重试，认证失败才长退避，免得把设备打挂。
public actor DeviceSession {
    public private(set) var snapshot = DeviceSnapshot()
    public var onSnapshot: ((DeviceSnapshot) -> Void)?
    public var onPortHistoryEvent: ((PortHistoryEvent) -> Void)?
    public var onLog: ((String) -> Void)?
    /// 认出设备真身后回调（上层存进配置，下次直接按 identifier 认设备）。
    public var onPeripheralIdentified: ((UUID) -> Void)?
    /// 上次连上的那台设备的 identifier。系统唤醒 / 重连后靠它从
    /// 「系统已连接设备」里认人，不用等广播。
    private var knownPeripheral: UUID?

    private let mac: [UInt8]
    private let token: [UInt8]
    private let deviceID: String
    private var connectionSessionID = UUID()
    public var pollInterval: TimeInterval = 2.0

    private var link: CBMibleLink?
    private var mible: MibleSession?
    private var running = false
    private var failures = 0
    /// 四口采集时的详情端口（1..4）。常规轮询让路，复用同一命令通道。
    public private(set) var capturePort: Int?
    private var captureTask: Task<Void, Never>?

    /// 记住某对端口（PIID 17 = C1/C2，PIID 18 = C3/A）最近一次主动查询的时间，避免空响应反复打扰设备。
    private var lastNegotiationAttempt: [UInt16: TimeInterval] = [:]

    /// 串行化命令事务并让用户操作优先抢占后台轮询，防止 Swift actor 重入导致 BLE 通道交错。
    private var transactionBusy = false
    private var urgentControlCount = 0
    private var controlRevision = 0
    private struct TransactionWaiter {
        let id: UUID
        let continuation: CheckedContinuation<Void, Error>
    }
    private var urgentWaiters: [TransactionWaiter] = []
    private var backgroundWaiters: [TransactionWaiter] = []

    public init(deviceID: String, mac: [UInt8], token: [UInt8], knownPeripheral: UUID? = nil) {
        self.deviceID = deviceID
        self.mac = mac
        self.token = token
        self.knownPeripheral = knownPeripheral
    }

    public func isRunning() -> Bool { running }

    /// 界面侧要在启动前注入这几项；actor 的存储属性不能从外面直接改，所以开三个门。
    public func setPollInterval(_ v: TimeInterval) { pollInterval = min(10, max(0.5, v)) }
    public func setLogHandler(_ handler: ((String) -> Void)?) { onLog = handler }
    public func setSnapshotHandler(_ handler: ((DeviceSnapshot) -> Void)?) { onSnapshot = handler }
    public func setPortHistoryHandler(_ handler: ((PortHistoryEvent) -> Void)?) { onPortHistoryEvent = handler }
    public func setPeripheralHandler(_ handler: ((UUID) -> Void)?) { onPeripheralIdentified = handler }

    public func start() async {
        guard !running, !Task.isCancelled else { return }
        running = true
        failures = 0
        log("[session] 开始")

        while running && !Task.isCancelled {
            do {
                try await connectOnce()
                failures = 0
                var nextPoll = ProcessInfo.processInfo.systemUptime
                while running && !Task.isCancelled {
                    guard let l = link, l.isConnected else { break }
                    // 四口采集复用同一命令通道，常规轮询先让路：
                    // 两路交错会把设备的命令通道挤乱（回读超时 / 端口无应答）。
                    if capturePort == nil {
                        let remaining = nextPoll - ProcessInfo.processInfo.systemUptime
                        if remaining > 0 {
                            try await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
                        }
                        guard running, !Task.isCancelled, link === l else { break }
                        try await refreshOnce()
                        nextPoll += pollInterval
                        let now = ProcessInfo.processInfo.systemUptime
                        if nextPoll < now {
                            nextPoll += (floor((now - nextPoll) / pollInterval) + 1) * pollInterval
                        }
                    } else {
                        try await Task.sleep(nanoseconds: UInt64(pollInterval * 1_000_000_000))
                    }
                }
                dropConnection()
                if running {
                    publish(status: "连接断了，正在重连…", connected: false, error: "设备断开")
                    log("[session] 连接断开，准备重连")
                    try? await Task.sleep(nanoseconds: 800_000_000)
                }
            } catch {
                // 异常退出前必须主动断开旧连接，否则充电器被旧连接占住会停止广播 FE95，后续重连一直扫不到
                dropConnection()
                failures += 1
                let msg = humanize(error)
                publish(status: "没连上", connected: false, error: msg)
                log("[fail#\(failures)] \(msg)")
                let delay = backoffSeconds(failures, error: error)
                log("[session] \(Int(delay)) 秒后重试")
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
        log("[session] 已停止")
    }

    public func stop() async {
        running = false
        let capture = captureTask
        capture?.cancel()
        await capture?.value
        captureTask = nil
        publish(status: "未连接", connected: false, error: nil)
        teardownLink()
    }

    /// 立刻重连：只断连接，不丢 CBCentralManager。
    /// （每次重连都新建 central 会越堆越多，旧连接还占着设备，最后谁都连不上。）
    public func reconnectNow() {
        dropConnection()
        publish(status: "正在连接…", connected: false, error: nil)
    }

    // MARK: - 连接与轮询

    /// 彻底丢掉整条链路（含 CBCentralManager）。只在停止 / 退出时用。
    private func teardownLink() {
        let old = link
        link = nil
        mible = nil
        if old != nil { recordDisconnectBoundary() }
        old?.onNotification = nil
        old?.onDisconnect = nil
        old?.onLog = nil
        old?.onPeripheralIdentified = nil
        old?.shutdown()
    }

    /// 只断连接 + 停扫描，保留同一个 CBMibleLink，下次重连复用它。
    private func dropConnection() {
        recordDisconnectBoundary()
        mible = nil
        link?.onNotification = nil
        link?.shutdown()
    }

    private func recordDisconnectBoundary() {
        onPortHistoryEvent?(.disconnected(PortHistoryBoundary(deviceID: deviceID,
            sessionID: connectionSessionID, wallTime: Date(),
            monotonicTime: ProcessInfo.processInfo.systemUptime)))
    }

    /// 复用同一条链路，没有才新建（回调只挂一次，挂多了会重复触发）。
    private func linkOrCreate() -> CBMibleLink {
        if let l = link {
            l.preferredIdentifier = knownPeripheral
            return l
        }
        let l = CBMibleLink()
        l.onLog = { [weak self, weak l] s in
            Task { await self?.handleLinkLog(l, s) }
        }
        l.onDisconnect = { [weak self, weak l] why in
            Task { await self?.handleDisconnect(l, why) }
        }
        l.preferredIdentifier = knownPeripheral
        return l
    }

    /// 记住设备 identifier：变了才更新并通知上层存盘。
    private func rememberPeripheral(_ id: UUID, from source: CBMibleLink?) {
        guard let source, link === source else { return }
        guard knownPeripheral != id else { return }
        knownPeripheral = id
        log("[session] 已记住设备标识")
        onPeripheralIdentified?(id)
    }

    private func connectOnce() async throws {
        connectionSessionID = UUID()
        // 只断连接：残留连接必须拆掉（否则设备停广播、扫不到），但 central 要留着。
        dropConnection()
        publish(status: "正在连接…", connected: false, error: nil)

        let l = linkOrCreate()
        link = l
        mible = nil

        try await l.connect(mac: mac)
        try Task.checkCancellation()
        guard running, link === l else { throw CancellationError() }
        let firmware = try? await l.readFirmware()
        try Task.checkCancellation()
        guard running, link === l else { throw CancellationError() }

        let session = try MibleSession(link: l, token: token)
        session.trace = { [weak self] t in Task { await self?.log(t) } }
        session.onPush = { [weak self, weak session] message in
            guard let session else { return }
            await self?.handlePush(message, from: session)
        }
        l.onNotification = { ch, data in session.handleNotification(ch, data) }
        mible = session

        publish(status: "正在认证…", connected: false, error: nil)
        let started = Date()
        try await session.authenticate()
        try Task.checkCancellation()
        guard running, mible === session else { throw CancellationError() }
        if let id = l.preferredIdentifier { rememberPeripheral(id, from: l) }
        let ms = Int(Date().timeIntervalSince(started) * 1000)
        log("[ok] 认证完成 \(ms)ms 固件=\(firmware ?? "?")")

        var snap = snapshot
        snap.connected = true
        snap.status = "已连接"
        snap.error = nil
        snap.firmware = firmware
        snapshot = snap
    }

    private func handleLinkLog(_ source: CBMibleLink?, _ msg: String) {
        guard let source, link === source else { return }
        log(msg)
    }

    private func handlePush(_ message: MiotMessage, from session: MibleSession) {
        guard mible === session, link?.isConnected == true, message.isPush, message.siid == 2 else { return }
        if message.piid == 17 || message.piid == 18 {
            guard message.errorCode == 0, message.valueBytes.count == 4, let value = message.uintValue else { return }
            applyNegotiations(value, piid: message.piid)
            return
        }
        if message.piid == 16 {
            if let mask = message.uintValue {
                applyPortSwitch(mask)
                return
            }
            guard urgentControlCount == 0 else { return }
            Task { [weak self, weak session] in
                guard let self, let session else { return }
                await self.refreshPortSwitch(from: session)
            }
            return
        }
        guard (1...4).contains(Int(message.piid)), message.errorCode == 0,
              let data = PortData.parse(message.valueBytes) else { return }
        let index = Int(message.piid) - 1
        let wallTime = Date()
        let monotonicTime = ProcessInfo.processInfo.systemUptime
        var snap = snapshot
        snap.ports[index].apply(data, at: wallTime, monotonicTime: monotonicTime)
        snap.at = wallTime
        updatePorts(snap)
        publishHistorySample(data, port: index, snapshot: snap, at: wallTime,
                             monotonicTime: monotonicTime, source: .push)
        if snapshot.connected { onSnapshot?(snapshot) }
    }

    // 轮询期间可能收到更新的协商推送。仅在同一负载持续工作时沿用。
    private func updatePorts(_ next: DeviceSnapshot) {
        for index in next.ports.indices {
            let old = snapshot.ports[index], port = next.ports[index]
            let oldActive = old.enabled && old.hasData && !old.idle
            let newActive = port.enabled && port.hasData && !port.idle
            if !newActive || port.state != old.state || port.code != old.code {
                deviceSettings.negotiations[index] = nil
            }
            if oldActive != newActive || port.state != old.state || port.code != old.code {
                lastNegotiationAttempt.removeValue(forKey: index < 2 ? 17 : 18)
            }
        }
        snapshot = next
        snapshot.negotiations = deviceSettings.negotiations
    }

    private func applyNegotiations(_ value: UInt32?, piid: UInt16) {
        let pair = value.map(Negotiation.split)
        let start = piid == 17 ? 0 : 2
        for (offset, result) in [pair?.high, pair?.low].enumerated() {
            let port = snapshot.ports[start + offset]
            let active = port.enabled && port.hasData && !port.idle
            deviceSettings.negotiations[start + offset] = active && result?.code != 0 ? result : nil
        }
        guard snapshot.negotiations != deviceSettings.negotiations else { return }
        snapshot.negotiations = deviceSettings.negotiations
        if snapshot.connected { onSnapshot?(snapshot) }
    }

    private func readNegotiations(_ piid: UInt16, from session: MibleSession) async {
        do {
            let reply = try await session.sendCommand(siid: 2, piid: piid, timeout: 3)
            guard mible === session, snapshot.connected else { return }
            let valid = reply?.errorCode == 0 && reply?.valueBytes.count == 4
            applyNegotiations(valid ? reply?.uintValue : nil, piid: piid)
        } catch is CancellationError {
        } catch {
            guard mible === session else { return }
            applyNegotiations(nil, piid: piid)
            log("[settings] 协商协议读取失败：\(error)")
        }
    }

    /// 只在查看带载端口且缺少协商回读时读一次，不加入常规轮询。
    public func readNegotiation(for port: PortSlot) async {
        do {
            try await withTransactionLock(urgent: false) {
                guard let session = mible, session.authenticated, snapshot.connected,
                      snapshot.negotiations[port.zeroBasedIndex] == nil else { return }
                await readNegotiations(port.index <= 2 ? 17 : 18, from: session)
            }
        } catch is CancellationError {
        } catch {
            log("[settings] \(port.name) 协商请求失败：\(error)")
        }
    }

    /// 仅对当前处于输出状态且尚未获得协商协议的端口组按需补读一次 PIID 17 / 18，带冷却时间防止重复打扰设备。
    public func readActiveNegotiations(cooldown: TimeInterval = 10) async {
        guard snapshot.connected else { return }
        let mask = snapshot.missingActiveNegotiationMask
        guard mask != 0 else { return }

        var neededPiids: [UInt16] = []
        if (mask & 0b0011) != 0 { neededPiids.append(17) }
        if (mask & 0b1100) != 0 { neededPiids.append(18) }

        for piid in neededPiids {
            let now = ProcessInfo.processInfo.systemUptime
            if let prev = lastNegotiationAttempt[piid], now - prev < cooldown { continue }
            lastNegotiationAttempt[piid] = now
            do {
                try await withTransactionLock(urgent: false) {
                    guard let session = mible, session.authenticated, snapshot.connected else { return }
                    let currentMask = snapshot.missingActiveNegotiationMask
                    let groupBit = piid == 17 ? 0b0011 : 0b1100
                    guard (currentMask & groupBit) != 0 else { return }
                    await readNegotiations(piid, from: session)
                }
            } catch is CancellationError {
                return
            } catch {
                log("[settings] PIID \(piid) 协商按需读取失败：\(error)")
            }
        }
    }

    private func refreshPortSwitch(from session: MibleSession) async {
        guard urgentControlCount == 0, mible === session, session.authenticated, link?.isConnected == true else { return }
        do {
            guard let message = try await withTransactionLock(urgent: false, {
                guard urgentControlCount == 0, mible === session, session.authenticated,
                      link?.isConnected == true else { throw CancellationError() }
                return try await session.sendCommand(siid: 2, piid: 16, timeout: 4)
            }), mible === session, link?.isConnected == true,
                  message.errorCode == 0, let mask = message.uintValue else { return }
            applyPortSwitch(mask)
        } catch is CancellationError {
        } catch {
            log("[session] 端口开关推送后回读失败：\(error)")
        }
    }

    private func handleDisconnect(_ source: CBMibleLink?, _ why: String) {
        guard let source, link === source else { return }
        log("[session] 断开：\(why)")
        publish(status: "连接断了，正在重连…", connected: false, error: why)
    }

    private func publishHistorySample(_ data: PortData, port: Int, snapshot: DeviceSnapshot,
                                     at wallTime: Date, monotonicTime: Double, source: PortSampleSource,
                                     maximumInterval: Double? = nil) {
        guard snapshot.connected else { return }
        let slot = snapshot.ports[port]
        let sample = PortHistorySample(deviceID: deviceID, portIndex: port + 1,
            sessionID: connectionSessionID, wallTime: wallTime, monotonicTime: monotonicTime,
            source: source, data: data,
            sharedOwner: snapshot.pairMerged && port >= 2 ? snapshot.mergedOwner : nil,
            isSharedPassenger: snapshot.isMergedPassenger(slot),
            maximumInterval: maximumInterval ?? (source == .poll ? pollInterval * 1.5 : PowerHistory.maximumSampleGap))
        onPortHistoryEvent?(sample.isSharedPassenger ? .sharedPassenger(sample) : .measured(sample))
    }

    private typealias PortReading = (data: PortData, at: Date, uptime: Double)

    // 同轮读完再处理 C3+A，保留逐口应答时间。更新的推送已单独入账。
    private func publishRound(_ readings: [PortReading?], snapshot round: DeviceSnapshot,
                              maximumInterval: Double? = nil) {
        for index in readings.indices {
            guard let (data, at, uptime) = readings[index],
                  (snapshot.ports[index].sampledUptime ?? -.infinity) <= uptime else { continue }
            publishHistorySample(data, port: index, snapshot: round, at: at,
                                 monotonicTime: uptime, source: .poll, maximumInterval: maximumInterval)
        }
    }

    private func refreshOnce() async throws {
        guard let session = mible, session.authenticated else { throw MibleError.notAuthenticated }
        let revision = controlRevision
        let previousSamples = snapshot.ports.map(\.sampledUptime)

        var snap = snapshot
        snap.connected = true
        snap.status = "已连接"
        snap.error = nil

        if urgentControlCount > 0 || capturePort != nil { return }
        if let m = try await withTransactionLock(urgent: false, {
            guard mible === session, session.authenticated else { throw CancellationError() }
            let message = try await session.sendCommand(siid: 2, piid: 16, timeout: 4)
            guard mible === session else { throw CancellationError() }
            return message
        }), m.errorCode == 0, let v = m.uintValue {
            snap.portSwitch = Int(v & 0x0F)
        }

        if urgentControlCount > 0 || capturePort != nil { return }
        try await withTransactionLock(urgent: false) {
            guard mible === session, session.authenticated else { throw CancellationError() }
            let message = try await session.sendCommand(siid: 2, piid: 5, timeout: 4)
            guard mible === session, link?.isConnected == true else { throw CancellationError() }
            if let message, message.errorCode == 0, let first = message.valueBytes.first {
                snapshot.sceneMode = Int(first)
            }
        }
        var readings = [PortReading?](repeating: nil, count: 4)
        for i in 0..<4 {
            if urgentControlCount > 0 || capturePort != nil { return }
            var slot = snap.ports[i]
            slot.hasData = false
            slot.enabled = (snap.portSwitch & (1 << i)) != 0
            if let m = try await withTransactionLock(urgent: false, {
                guard mible === session, session.authenticated else { throw CancellationError() }
                let message = try await session.sendCommand(siid: 2, piid: UInt16(i + 1), timeout: 2.5)
                guard mible === session else { throw CancellationError() }
                return message
            }), m.errorCode == 0, let d = PortData.parse(m.valueBytes) {
                let wallTime = Date()
                let monotonicTime = ProcessInfo.processInfo.systemUptime
                slot.apply(d, at: wallTime, monotonicTime: monotonicTime)
                readings[i] = (d, wallTime, monotonicTime)
            } else if snapshot.ports[i].sampledUptime == previousSamples[i] {
                let wallTime = Date()
                let monotonicTime = ProcessInfo.processInfo.systemUptime
                onPortHistoryEvent?(.missing(PortHistoryBoundary(deviceID: deviceID, portIndex: i + 1,
                    sessionID: connectionSessionID, wallTime: wallTime, monotonicTime: monotonicTime)))
            }
            snap.ports[i] = slot
        }
        snap.at = Date()

        guard controlRevision == revision, mible === session, link?.isConnected == true else { return }
        snap.sceneMode = snapshot.sceneMode
        publishRound(readings, snapshot: snap)
        var receivedPush = false
        for index in snap.ports.indices
        where snapshot.ports[index].sampledUptime.map({ $0 > (snap.ports[index].sampledUptime ?? -.infinity) }) == true {
            var port = snapshot.ports[index]
            port.enabled = snap.ports[index].enabled
            snap.ports[index] = port
            receivedPush = true
        }
        if !receivedPush && readings.allSatisfy({ $0 == nil }) { throw MibleError.timeout("四个端口都没有应答") }

        updatePorts(snap)
        onSnapshot?(snapshot)
    }

    // MARK: - 控制

    /// index: 0=C1 1=C2 2=C3 3=USB-A。读-改-写，不会影响其它口。
    public func setPortEnabled(_ index: Int, _ enabled: Bool) async throws {
        try await setPortSwitch(index, enabled: enabled)
    }

    /// 等待窗口结束后不再发送关电帧。
    public func closeScheduledPorts(_ index: Int?, deadline: Date) async throws {
        try await setPortSwitch(index, enabled: false, deadline: deadline)
    }

    private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws {
        if let index, !(0..<4).contains(index) { throw MibleError.auth("端口序号只能是 0~3") }
        guard let session = mible, session.authenticated, link?.isConnected == true else {
            throw MibleError.notAuthenticated
        }

        urgentControlCount += 1
        controlRevision += 1
        defer { urgentControlCount -= 1 }

        try await withTransactionLock(urgent: true, startBefore: deadline) {
            try Task.checkCancellation()
            guard mible === session, session.authenticated, link?.isConnected == true else { throw CancellationError() }
            let next: UInt32
            if let index {
                guard let current = try await session.sendCommand(siid: 2, piid: 16, timeout: 4),
                      current.errorCode == 0, let value = current.uintValue else {
                    throw MibleError.timeout("未读到端口开关状态，本次没有写入")
                }
                guard mible === session, link?.isConnected == true else { throw CancellationError() }
                let bit = UInt32(1) << UInt32(index)
                next = enabled ? (value | bit) : (value & ~bit)
            } else {
                next = enabled ? 0x0F : 0
            }
            try Task.checkCancellation()
            guard mible === session, link?.isConnected == true else { throw CancellationError() }

            _ = try await session.sendCommand(siid: 2, piid: 16, value: next, timeout: 6,
                                              writeDeadline: deadline)
            guard mible === session, link?.isConnected == true else { throw CancellationError() }
            // 固件在写入 1.2–2.4 秒后才可能更新开关状态。
            var confirmed: UInt32?
            var lastReadSucceeded = false
            for _ in 0..<4 {
                try await Task.sleep(nanoseconds: 700_000_000)
                guard mible === session, link?.isConnected == true else { throw CancellationError() }
                let message = try await session.sendCommand(siid: 2, piid: 16, timeout: 4)
                guard mible === session, link?.isConnected == true else { throw CancellationError() }
                if let message, message.errorCode == 0, let value = message.uintValue {
                    confirmed = value
                    lastReadSucceeded = true
                    if value == next { break }
                } else {
                    lastReadSucceeded = false
                }
            }
            guard mible === session, let back = confirmed else {
                throw MibleError.timeout("已写入，但回读失败，实际状态未知")
            }
            applyPortSwitch(back)
            guard lastReadSucceeded else {
                throw MibleError.timeout("已写入，但最后一次回读失败，实际状态未知")
            }
            if back != next {
                throw MibleError.auth(String(format: "设备只接受了 0x%02X（请求 0x%02X），可能是该口不支持", back, next))
            }
        }
    }

    private func applyPortSwitch(_ mask: UInt32) {
        // 使正在执行的整轮刷新失效，避免它用更早的开关读数覆盖此状态。
        controlRevision += 1
        var snap = snapshot
        snap.portSwitch = Int(mask & 0x0F)
        for index in snap.ports.indices {
            snap.ports[index].enabled = (snap.portSwitch & (1 << index)) != 0
        }
        updatePorts(snap)
        if snapshot.connected { onSnapshot?(snapshot) }
    }

    /// 切换充电模式（SIID=2 PIID=5，取值 1~4）。
    public func setSceneMode(_ mode: Int) async throws {
        guard mode >= 1 && mode <= 4 else { throw MibleError.auth("充电模式只有 1~4") }
        guard let session = mible, session.authenticated else { throw MibleError.notAuthenticated }

        urgentControlCount += 1
        controlRevision += 1
        defer { urgentControlCount -= 1 }

        try await withTransactionLock(urgent: true) {
            try Task.checkCancellation()
            guard mible === session, session.authenticated else { throw CancellationError() }

            snapshot.sceneMode = 0
            _ = try await session.sendCommand(siid: 2, piid: 5, value: UInt32(mode), timeout: 6)
            guard mible === session else { throw CancellationError() }
            guard let m = try await session.sendCommand(siid: 2, piid: 5, timeout: 4),
                  m.errorCode == 0, let first = m.valueBytes.first else {
                throw MibleError.timeout("充电模式已写入，但回读失败，实际状态未知")
            }
            guard mible === session, link?.isConnected == true else { throw CancellationError() }
            snapshot.sceneMode = Int(first)
            onSnapshot?(snapshot)
            if Int(first) != mode {
                throw MibleError.auth("设备只接受了模式 \(first)（请求 \(mode)）")
            }
        }
    }

    // MARK: - 设备设置（屏幕 / 供电 / 定时）

    /// 最近一次读到的设置。界面上「改完立刻显示」用得到，读不到就是空的。
    public private(set) var deviceSettings = DeviceSettings()

    /// 读一整份设置。逐条 GET，**读不到的留 nil**，不同固件的可答项不一样
    /// （倒计时在有的固件上是 ACK-only，回读直接超时）。
    /// 十来条 GET 连发，整段当一个事务握着命令通道：和轮询交错时设备会把后面几条吞掉，
    /// 表现就变成「这一项不存在」。用 urgent 抢，别让后台轮询插进来。
    public func reloadSettings() async -> DeviceSettings {
        guard let session = mible, session.authenticated else { return deviceSettings }

        let loaded: DeviceSettings? = try? await withTransactionLock(urgent: true) {
            var out = DeviceSettings()

            func get(_ piid: UInt16) async -> UInt32? {
                guard mible === session, session.authenticated else { return nil }
                let m = try? await session.sendCommand(siid: 2, piid: piid, timeout: 3)
                guard mible === session else { return nil }
                guard let m, m.errorCode == 0, let v = m.uintValue else { return nil }
                return v
            }

            if let v = await get(6) { out.screenTimeout = Int(v) }
            if let v = await get(19) { out.idleScreenOff = v != 0 }
            if let v = await get(20) { out.screenLock = v != 0 }
            if let v = await get(15) { out.usbALowCurrent = v != 0 }
            if let v = await get(13) { out.language = Int(v) }
            if let v = await get(21) { out.protocolFlags = v }
            for i in 0..<4 {
                if let v = await get(UInt16(9 + i)) { out.countdowns[i] = Int(v) }
            }
            for piid in UInt16(17)...18 {
                guard mible === session, snapshot.connected else { return deviceSettings }
                await readNegotiations(piid, from: session)
            }
            out.at = Date()
            return out
        }
        guard var out = loaded else { return deviceSettings }
        guard mible === session, snapshot.connected else { return deviceSettings }
        out.negotiations = snapshot.negotiations

        log("[settings] 读到 \(out.loadedCount) 项：息屏=\(optText(out.screenTimeout)) "
            + "空闲息屏=\(optText(out.idleScreenOff)) 方向锁=\(optText(out.screenLock)) "
            + "A小电流=\(optText(out.usbALowCurrent)) 语言=\(optText(out.language)) "
            + "协议位=\(out.protocolFlags.map { String(format: "0x%08X", $0) } ?? "?") "
            + "倒计时=\(out.countdowns.map { optText($0) }.joined(separator: "/"))")

        deviceSettings = out
        return out
    }

    private func optText<T>(_ v: T?) -> String { v.map { "\($0)" } ?? "?" }

    public func setScreenTimeout(_ value: Int) async throws {
        guard ScreenTimeout(rawValue: value) != nil else {
            throw MibleError.auth("息屏时间只有 1~5 这几个取值")
        }
        try await writeSetting(piid: 6, value: UInt32(value), name: "息屏时间", strict: true)
        deviceSettings.screenTimeout = value
    }

    public func setIdleScreenOff(_ on: Bool) async throws {
        try await writeSetting(piid: 19, value: on ? 1 : 0, name: "空闲息屏", strict: true)
        deviceSettings.idleScreenOff = on
    }

    public func setScreenLock(_ on: Bool) async throws {
        try await writeSetting(piid: 20, value: on ? 1 : 0, name: "方向锁", strict: true)
        deviceSettings.screenLock = on
    }

    public func setUSBLowCurrent(_ on: Bool) async throws {
        try await writeSetting(piid: 15, value: on ? 1 : 0, name: "USB-A 小电流", strict: true)
        deviceSettings.usbALowCurrent = on
    }

    public func setLanguage(_ value: Int) async throws {
        guard value == 0 || value == 1 else { throw MibleError.auth("语言只有 0=EN / 1=中文") }
        try await writeSetting(piid: 13, value: UInt32(value), name: "语言", strict: true)
        deviceSettings.language = value
    }

    /// 关掉某一口的某一种快充协议。PIID 21 是 32 位掩码，必须读-改-写。
    public func setProtocol(_ cap: ProtocolCap, port: Int, on: Bool) async throws {
        guard let bit = cap.bit(port: port) else {
            throw MibleError.auth("\(PortData.portName(port)) 没有 \(cap.label) 这一项")
        }
        guard let session = mible, session.authenticated else { throw MibleError.notAuthenticated }
        urgentControlCount += 1
        defer { urgentControlCount -= 1 }

        try await withTransactionLock(urgent: true) {
            try Task.checkCancellation()
            guard mible === session, session.authenticated else { throw CancellationError() }

            // 读不到基线就拒绝写入：按 0 兜底等于把别的协议全关掉
            guard let curMsg = try await session.sendCommand(siid: 2, piid: 21, timeout: 4),
                  curMsg.errorCode == 0, let cur = curMsg.uintValue else {
                throw MibleError.timeout("读取协议开关失败（设备无响应），为了不误改其它协议，本次没有写入")
            }
            guard mible === session else { throw CancellationError() }
            let mask = UInt32(1) << bit
            let next = on ? (cur | mask) : (cur & ~mask)

            _ = try await session.sendCommand(siid: 2, piid: 21, value: next, timeout: 6)
            guard mible === session else { throw CancellationError() }
            guard let backMsg = try await session.sendCommand(siid: 2, piid: 21, timeout: 4),
                  backMsg.errorCode == 0,
                  let back = backMsg.uintValue else {
                throw MibleError.timeout("已写入，但回读失败，实际状态未知")
            }
            guard mible === session else { throw CancellationError() }
            deviceSettings.protocolFlags = back
            log(String(format: "[settings] 协议 %@ %@ -> 请求 0x%08X，回读 0x%08X",
                       PortData.portName(port), cap.label, next, back))
            if back != next {
                throw MibleError.auth(String(format: "设备只接受了 0x%08X（请求 0x%08X），可能这一项不支持", back, next))
            }
        }
    }

    /// 某口定时断电（PIID 9~12，分钟，0 = 取消）。
    public func setCountdown(port: Int, minutes: Int) async throws {
        guard (1...4).contains(port) else { throw MibleError.auth("端口序号只能是 1~4") }
        guard (0...1440).contains(minutes) else { throw MibleError.auth("倒计时只能是 0~1440 分钟") }
        try await writeSetting(piid: UInt16(8 + port), value: UInt32(minutes),
                               name: "\(PortData.portName(port)) 定时断电", strict: false)
        deviceSettings.countdowns[port - 1] = minutes
    }

    /// 写单个属性的通用流程：SET → 回读 → 比对。
    /// 倒计时这类属性回读的可能是「剩余时间」而不是设定值，所以 `strict: false`
    /// 只记日志不报错，免得把成功的写入报成失败。
    private func writeSetting(piid: UInt16, value: UInt32, name: String,
                              strict: Bool) async throws {
        guard let session = mible, session.authenticated else { throw MibleError.notAuthenticated }
        urgentControlCount += 1
        defer { urgentControlCount -= 1 }

        try await withTransactionLock(urgent: true) {
            try Task.checkCancellation()
            guard mible === session, session.authenticated else { throw CancellationError() }

            _ = try await session.sendCommand(siid: 2, piid: piid, value: value, timeout: 6)
            guard mible === session else { throw CancellationError() }
            guard let backMsg = try await session.sendCommand(siid: 2, piid: piid, timeout: 4),
                  backMsg.errorCode == 0,
                  let back = backMsg.uintValue else {
                throw MibleError.timeout("「\(name)」已写入，但回读失败，实际状态未知")
            }
            guard mible === session else { throw CancellationError() }
            log("[settings] \(name) 写 \(value)，回读 \(back)")
            if strict && back != value {
                throw MibleError.auth("「\(name)」设备只接受了 \(back)（请求 \(value)），可能这一项不支持")
            }
        }
    }

    // MARK: - 四口采集

    /// 每秒串行读取四口，返回采集开始时间。连续 30 秒无输出、无读数或断连时结束。
    /// 采样明细通过回调交给界面层持久化；此处不写文件，也不记录明细到日志。
    @discardableResult
    public func startCapture(port: Int, cableLabels: [Int: String]? = nil,
                             onUpdate: @escaping @Sendable ([CaptureAccumulator], Double?) -> Void,
                             onFinish: @escaping @Sendable ([CaptureResult]) async -> Void) -> Date? {
        guard captureTask == nil, (1...4).contains(port) else { return nil }
        guard let session = mible, session.authenticated, link?.isConnected == true else { return nil }
        let started = Date()
        let startedUptime = ProcessInfo.processInfo.systemUptime
        let capture = FourPortCapture(startedAt: started, uptime: startedUptime,
                                      sceneMode: snapshot.sceneMode, cableLabels: cableLabels)
        capturePort = port
        log("[capture] 开始四口采集，详情 \(PortData.portName(port))，四路串行读取")
        captureTask = Task { [weak self] in
            await self?.runCapture(session: session, capture: capture, onUpdate: onUpdate, onFinish: onFinish)
        }
        return started
    }

    public func stopCapture() {
        guard captureTask != nil else { return }
        log("[capture] 手动停止")
        captureTask?.cancel()
    }

    private func runCapture(session: MibleSession, capture initial: FourPortCapture,
                            onUpdate: @Sendable ([CaptureAccumulator], Double?) -> Void,
                            onFinish: @Sendable ([CaptureResult]) async -> Void) async {
        var capture = initial
        var reason: CaptureEndReason = .noData
        // 每轮目标 1 秒；四口串行应答若超时，不补采，保存各口真实时间。
        var nextTick = capture.startedUptime

        while !Task.isCancelled {
            // 四口持续无读数或无输出 30 秒后结束。
            let now = ProcessInfo.processInfo.systemUptime
            if now - capture.lastGood >= 30 {
                reason = .noData
                break
            }
            if now - capture.lastActive >= 30 {
                reason = .noLoad
                break
            }

            guard let l = link, l.isConnected else {
                reason = .disconnected
                break
            }
            guard mible === session, session.authenticated else {
                reason = .disconnected
                break
            }

            var round = snapshot
            for index in round.ports.indices { round.ports[index].hasData = false }
            var readings = [PortReading?](repeating: nil, count: 4)
            for index in 0..<4 {
                if Task.isCancelled { break }
                do {
                    let msg = try await withTransactionLock(urgent: false) {
                        try Task.checkCancellation()
                        guard mible === session, session.authenticated, link?.isConnected == true else {
                            throw CancellationError()
                        }
                        round.ports[index].enabled = snapshot.ports[index].enabled
                        return try await session.sendCommand(siid: 2, piid: UInt16(index + 1), timeout: 2.0)
                    }
                    if let msg, msg.errorCode == 0, let data = PortData.parse(msg.valueBytes) {
                        let at = Date()
                        let uptime = ProcessInfo.processInfo.systemUptime
                        readings[index] = (data, at, uptime)
                        round.ports[index].apply(data, at: at, monotonicTime: uptime)
                    }
                } catch is CancellationError {
                    break
                } catch {
                    log("[capture] \(PortData.portName(index + 1)) 缺读：\(error)")
                }
                guard mible === session, l.isConnected else { break }
                if readings[index] == nil, snapshot.ports[index].sampledUptime == round.ports[index].sampledUptime {
                    onPortHistoryEvent?(.missing(PortHistoryBoundary(deviceID: deviceID,
                        portIndex: index + 1, sessionID: connectionSessionID,
                        wallTime: Date(), monotonicTime: ProcessInfo.processInfo.systemUptime)))
                }
            }

            // 等 C3 和 A 都读过再判定共用通道。中途停止或断连也保存本轮已收到的样本。
            let connected = mible === session && l.isConnected && snapshot.connected
            capture.record(round)
            if connected {
                publishRound(readings, snapshot: round, maximumInterval: CaptureAccumulator.maximumSampleGap)
            }
            onUpdate(capture.ports, capture.peakPower)
            if Task.isCancelled { break }
            guard connected else {
                reason = .disconnected
                break
            }
            var snap = snapshot
            for index in snap.ports.indices {
                if let pushed = snap.ports[index].sampledUptime,
                   pushed > (round.ports[index].sampledUptime ?? -.infinity) { continue }
                round.ports[index].enabled = snap.ports[index].enabled
                snap.ports[index] = round.ports[index]
            }
            snap.at = Date()
            updatePorts(snap)
            onSnapshot?(snapshot)
            if !Task.isCancelled && snapshot.missingActiveNegotiationMask != 0 {
                await readActiveNegotiations(cooldown: 10)
            }

            // 下一拍：按绝对时刻推进，命令往返的时间算在这 1 秒里。
            nextTick += 1.0
            if nextTick < ProcessInfo.processInfo.systemUptime {
                // 这一轮严重超时（GET 吃满 2 秒 / 通道被别的命令占着），
                // 不补采追帧，直接对齐到当下，免得连发一串命令把设备挤爆。
                nextTick = ProcessInfo.processInfo.systemUptime
            }
            // 一次睡到下一拍；停止采集会取消睡眠，再统一生成停止结果。
            let remaining = nextTick - ProcessInfo.processInfo.systemUptime
            if remaining > 0 {
                try? await Task.sleep(nanoseconds: UInt64(remaining * 1_000_000_000))
            }
        }

        if Task.isCancelled { reason = .stopped }
        captureTask = nil
        capturePort = nil
        let ended = capture.startedAt.addingTimeInterval(ProcessInfo.processInfo.systemUptime - capture.startedUptime)
        let results = capture.results(endedAt: ended, reason: reason, firmware: snapshot.firmware)
        log("[capture] 四口结束：\(results.map { "\($0.portName) \($0.stats.sampleCount)次 \($0.energyText)Wh" }.joined(separator: " · "))，\(reason.shortText)")
        await onFinish(results)
    }

    // MARK: - 内部

    private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T {
        if let startBefore {
            while transactionBusy && Date() < startBefore {
                try Task.checkCancellation()
                try await Task.sleep(nanoseconds: 25_000_000)
            }
            guard Date() < startBefore else { throw MibleError.timeout("到点时蓝牙通道忙，已放弃本次") }
        }

        let id = UUID()
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
                if Task.isCancelled {
                    cont.resume(throwing: CancellationError())
                } else if !transactionBusy {
                    transactionBusy = true
                    cont.resume()
                } else {
                    let waiter = TransactionWaiter(id: id, continuation: cont)
                    if urgent {
                        urgentWaiters.append(waiter)
                    } else {
                        backgroundWaiters.append(waiter)
                    }
                }
            }
        } onCancel: {
            Task { await self.cancelTransactionWaiter(id) }
        }

        defer {
            resumeNextTransactionWaiter()
        }
        try Task.checkCancellation()
        return try await body()
    }

    private func cancelTransactionWaiter(_ id: UUID) {
        if let index = urgentWaiters.firstIndex(where: { $0.id == id }) {
            urgentWaiters.remove(at: index).continuation.resume(throwing: CancellationError())
        } else if let index = backgroundWaiters.firstIndex(where: { $0.id == id }) {
            backgroundWaiters.remove(at: index).continuation.resume(throwing: CancellationError())
        }
    }

    private func resumeNextTransactionWaiter() {
        if !urgentWaiters.isEmpty {
            transactionBusy = true
            urgentWaiters.removeFirst().continuation.resume()
        } else if !backgroundWaiters.isEmpty {
            transactionBusy = true
            backgroundWaiters.removeFirst().continuation.resume()
        } else {
            transactionBusy = false
        }
    }

    private func publish(status: String, connected: Bool, error: String?) {
        let wasConnected = snapshot.connected
        var snap = snapshot
        snap.connected = connected
        snap.status = status
        snap.error = error
        if !connected {
            snap.sceneMode = 0
            lastNegotiationAttempt.removeAll()
            for index in snap.ports.indices {
                snap.ports[index].hasData = false
                snap.ports[index].idle = true
            }
        }
        updatePorts(snap)
        if wasConnected && !connected {
            onPortHistoryEvent?(.disconnected(PortHistoryBoundary(deviceID: deviceID,
                sessionID: connectionSessionID, wallTime: snap.at,
                monotonicTime: ProcessInfo.processInfo.systemUptime)))
        }
        onSnapshot?(snapshot)
    }

    private func backoffSeconds(_ failures: Int, error: Error) -> TimeInterval {
        let isAuthenticationFailure: Bool
        if let error = error as? MibleError, case .authentication = error {
            isAuthenticationFailure = true
        } else {
            isAuthenticationFailure = false
        }
        let exponent = min(max(failures - 1, 0), isAuthenticationFailure ? 4 : 2)
        return (isAuthenticationFailure ? 5.0 : 2.0) * pow(2.0, Double(exponent))
    }

    private func log(_ s: String) { onLog?(s) }

    private func humanize(_ error: Error) -> String {
        if let e = error as? CBLinkError { return e.description }
        if let e = error as? MibleError { return e.description }
        return error.localizedDescription
    }
}
#endif
