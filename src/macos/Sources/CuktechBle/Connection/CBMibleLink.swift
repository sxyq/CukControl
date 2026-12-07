#if canImport(CoreBluetooth)
import Foundation
import CoreBluetooth
import CuktechCore

/// MiBeacon (0xFE95) 广播里的身份信息。macOS 不给 BD_ADDR，
/// 但小米的广播里自带 MAC，所以匹配设备靠它（这是 kairui1108/cuktech-ble-server
/// darwin 分支的做法，也是 mac-plan.md §1 里写的那条）。
public struct MiBeaconAdvertisement: Equatable, Sendable {
    public let mac: [UInt8]        // 6 字节，从高到低，如 3C:CD:73:27:61:A0
    public let productId: UInt16
    public let frameCounter: UInt8

    public var macString: String {
        mac.map { String(format: "%02X", $0) }.joined(separator: ":")
    }

    /// 解析 0xFE95 服务数据。
    ///   帧控制(2, LE) | productId(2, LE) | 计数(1) | MAC(6, 小端) [| 能力位/对象...]
    /// macOS 交过来的是**不带服务 UUID 头**的裸 payload，这里也兼容多带 `95 FE` 的情况。
    public static func parse(serviceData: Data) -> MiBeaconAdvertisement? {
        var b = [UInt8](serviceData)
        // CoreBluetooth 交给我们的就是裸 payload（实测这台机器是
        // `10 59 | 0E 66 | 00 | 30 8B 31 73 CD 3C`，前两字节是帧控制而不是 95 FE）。
        // 但个别环境会把 2 字节 UUID 头一起塞进来，所以两种布局都接受。
        if b.count >= 2 && b[0] == 0x95 && b[1] == 0xFE {
            b.removeFirst(2)
        }
        guard b.count >= 11 else { return nil }
        let frameCtrl = UInt16(b[0]) | (UInt16(b[1]) << 8)
        guard (frameCtrl >> 4) & 1 == 1 else { return nil }   // 只有置位时后面才带 MAC
        let productId = UInt16(b[2]) | (UInt16(b[3]) << 8)
        let counter = b[4]
        let macLe = Array(b[5..<11])
        return MiBeaconAdvertisement(mac: macLe.reversed(), productId: productId, frameCounter: counter)
    }
}

public enum CBLinkError: Error, CustomStringConvertible {
    case bluetoothUnavailable(String)
    case deviceNotFound(String)
    case timeout(String)
    case connectFailed(String)
    case characteristicMissing(String)
    case writeFailed(String)

    public var description: String {
        switch self {
        case .bluetoothUnavailable(let s): return "蓝牙不可用：\(s)"
        case .deviceNotFound(let s): return "没扫到设备：\(s)"
        case .timeout(let s): return "超时：\(s)"
        case .connectFailed(let s): return "连接失败：\(s)"
        case .characteristicMissing(let s): return "缺少特征：\(s)"
        case .writeFailed(let s): return "写入失败：\(s)"
        }
    }
}

/// CoreBluetooth 传输层：扫广播解 MAC → 连接 → 按 MIoT 特征名映射到 MibleChannel。
/// 实现 MibleLink（异步写/订阅），收到的通知交给 MibleSession.handleNotification。
///
/// 线程模型：所有 CB 回调都在同一个串行队列上，状态用 NSLock 保护；
/// 上层用「等标志位」的方式等待（不用 continuation，避免回调丢失导致挂死）。
public final class CBMibleLink: NSObject, MibleLink, @unchecked Sendable {
    private static let serviceUUID = CBUUID(string: "FE95")

    private var notificationHandler: ((MibleChannel, [UInt8]) -> Void)?
    private var disconnectHandler: ((String) -> Void)?
    private var logHandler: ((String) -> Void)?
    private var peripheralIdentifiedHandler: ((UUID) -> Void)?

    public var onNotification: ((MibleChannel, [UInt8]) -> Void)? {
        get { lock.withLock { notificationHandler } }
        set { lock.withLock { notificationHandler = newValue } }
    }
    public var onDisconnect: ((String) -> Void)? {
        get { lock.withLock { disconnectHandler } }
        set { lock.withLock { disconnectHandler = newValue } }
    }
    public var onLog: ((String) -> Void)? {
        get { lock.withLock { logHandler } }
        set { lock.withLock { logHandler = newValue } }
    }
    /// 认出设备真身（CBPeripheral.identifier）时回调一次，上层存下来下次直接认人。
    public var onPeripheralIdentified: ((UUID) -> Void)? {
        get { lock.withLock { peripheralIdentifiedHandler } }
        set { lock.withLock { peripheralIdentifiedHandler = newValue } }
    }

    /// 上次连上的那台设备。有了它，重连（尤其系统唤醒后）可以直接从
    /// 「系统里已连接的设备」中认出来，不用再等广播出现。
    public var preferredIdentifier: UUID? {
        get { lock.lock(); defer { lock.unlock() }; return preferred }
        set { lock.lock(); preferred = newValue; lock.unlock() }
    }

    private var preferred: UUID?

    private let lock = NSLock()
    private let queue = DispatchQueue(label: "io.github.blank2007.cuktechtray.ble")

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var service: CBService?
    private var chars: [MibleChannel: CBCharacteristic] = [:]

    private var centralState: CBManagerState = .unknown
    private var found: CBPeripheral?
    private var connected = false
    private var connectionGeneration: UInt64 = 0
    private var pendingConnectGeneration: UInt64?
    private var connectFailure: String?
    private var servicesDiscovered = false
    private var pendingServicesGeneration: UInt64?
    private var charsDiscovered = false
    private var pendingCharacteristicsGeneration: UInt64?
    private var notifyState: [MibleChannel: Bool] = [:]
    private var notifyErrors: [MibleChannel: String] = [:]
    private var activeNotify: [MibleChannel: (generation: UInt64, characteristic: CBCharacteristic)] = [:]
    private var writeDone = 0
    private var writeErrors: [String] = []
    private var pendingWriteGeneration: UInt64?
    private var pendingWriteCharacteristic: CBCharacteristic?
    private var pendingNotify: [MibleChannel: (generation: UInt64, characteristic: CBCharacteristic)] = [:]
    private var targetMAC: [UInt8] = []

    // 固件版本特征 0x0004：Windows 版靠 link.ReadShortAsync(0x0004) 读，macOS 走 readValue。
    private var firmwareChar: CBCharacteristic?
    private var firmwareValue: [UInt8]?
    private var firmwareDone = false
    private var firmwareGeneration: UInt64?

    public override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: queue, options: [CBCentralManagerOptionShowPowerAlertKey: true])
    }

    // MARK: - 对外

    /// 扫到 MAC 匹配的设备并连上，订阅关系留着由 MibleSession 发起。
    public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws {
        guard mac.count == 6 else { throw CBLinkError.deviceNotFound("MAC 格式不对") }
        // 上一轮如果没断干净，设备那边还挂着一条连接：广播扫不到、connect 也会被顶掉。
        await dropStaleConnection()

        let generation = lock.withLock {
            connectionGeneration &+= 1
            targetMAC = mac; found = nil; connected = false
            pendingConnectGeneration = nil; connectFailure = nil
            pendingServicesGeneration = nil; pendingCharacteristicsGeneration = nil
            activeNotify.removeAll()
            notifyErrors.removeAll()
            servicesDiscovered = false; charsDiscovered = false; chars.removeAll()
            return connectionGeneration
        }

        // 第一次启动时系统会弹「允许使用蓝牙」，弹窗没点掉之前 state 一直是 unknown，
        // 这里等 30 秒（而不是 10 秒），免得用户刚看到弹窗就被判定“连不上”进入退避。
        log("等蓝牙就绪（首次会弹权限框，请点“允许”）")
        do {
            try await waitUntil(30, generation: generation) {
                let state = self.readState()
                return state == .poweredOn || state == .poweredOff || state == .unauthorized || state == .unsupported
            }
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            throw CBLinkError.bluetoothUnavailable("蓝牙 30 秒内没就绪（state=\(readState().rawValue)，authorization=\(CBCentralManager.authorization.rawValue)），请在系统设置中允许 \(BuildInfo.appName) 使用蓝牙")
        }
        let state = readState()
        guard state == .poweredOn else {
            throw CBLinkError.bluetoothUnavailable("蓝牙不可用（state=\(state.rawValue)，authorization=\(CBCentralManager.authorization.rawValue)），请在系统设置中允许 \(BuildInfo.appName) 使用蓝牙")
        }
        // 系统里可能已经连着这台设备（上次没断开就退出、或刚唤醒还没恢复广播），
        // 能接管就接管——省掉一次扫描，也避免「扫不到广播 → 退避 → 再扫」的死循环。
        if let p = adoptableConnected() {
            log("系统里有已连接的设备，直接接管")
            try await finishConnect(p, generation: generation)
            return
        }
        log("蓝牙就绪，开始扫描")

        lock.withLock { central.scanForPeripherals(withServices: [Self.serviceUUID], options: nil) }
        do {
            try await waitUntil(scanTimeout, generation: generation) { self.readFound() != nil }
        } catch is CancellationError {
            lock.withLock { central.stopScan() }
            throw CancellationError()
        } catch {
            lock.withLock { central.stopScan() }
            // 扫描这段时间里系统可能刚把残留连接交回来，再看一眼再判死刑。
            if let p = adoptableConnected() {
                log("扫描超时，但系统里有已连接的设备，直接接管")
                try await finishConnect(p, generation: generation)
                return
            }
            throw CBLinkError.deviceNotFound("扫不到目标设备广播")
        }
        lock.withLock { central.stopScan() }
        guard let p = readFound() else {
            throw CBLinkError.deviceNotFound("扫不到目标设备广播")
        }
        log("扫到目标设备，开始连接")
        try await finishConnect(p, generation: generation)
    }

    /// 接管 / 连上一台具体的设备：装 delegate、等连接、发现服务与特征，
    /// 最后把 identifier 记下来交给上层存盘。
    private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws {
        let already = try lock.withLock { () throws -> Bool in
            guard connectionGeneration == generation else { throw CancellationError() }
            peripheral = p
            p.delegate = self
            servicesDiscovered = false
            charsDiscovered = false
            pendingServicesGeneration = nil
            pendingCharacteristicsGeneration = nil
            chars.removeAll()
            let already = (p.state == .connected)
            connected = already
            pendingConnectGeneration = already ? nil : generation
            connectFailure = nil
            if !already { central.connect(p, options: nil) }
            return already
        }

        if !already {
            do {
                try await waitUntil(15, generation: generation) {
                    self.isCurrent(generation, peripheral: p) &&
                        (self.readConnected() || self.readConnectFailure() != nil)
                }
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                throw CBLinkError.connectFailed("15 秒内没连上（系统里可能还留着旧连接）")
            }
            if let failure = readConnectFailure() { throw CBLinkError.connectFailed(failure) }
        }

        guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
        log("已连接，找服务")
        lock.withLock {
            pendingServicesGeneration = generation
            p.discoverServices([Self.serviceUUID])
        }
        try await waitUntil(10, generation: generation) { self.isCurrent(generation, peripheral: p) && self.readServicesDiscovered() }
        guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
        guard let svc = readService() else { throw CBLinkError.characteristicMissing("FE95 服务") }

        lock.withLock {
            pendingCharacteristicsGeneration = generation
            p.discoverCharacteristics(nil, for: svc)
        }
        try await waitUntil(10, generation: generation) { self.isCurrent(generation, peripheral: p) && self.readCharsDiscovered() }
        guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
        log("特征齐了：\(readCharNames())")

        // 记住这台设备：下次（比如系统唤醒后）按 identifier 认人，不用再靠广播。
        if preferredIdentifier != p.identifier {
            preferredIdentifier = p.identifier
            onPeripheralIdentified?(p.identifier)
        }
    }

    /// 断掉上一轮留下的连接（不动 central 本身）。
    /// macOS 上进程上次没断开就退出时，系统会留着「已连接」状态：
    /// 这时 scanForPeripherals 扫不到广播，connect 也会被残留连接顶掉。
    private func dropStaleConnection() async {
        let old = lock.withLock { () -> CBPeripheral? in
            connectionGeneration &+= 1
            let old = peripheral
            peripheral = nil
            service = nil
            connected = false
            servicesDiscovered = false
            charsDiscovered = false
            pendingConnectGeneration = nil
            connectFailure = nil
            pendingServicesGeneration = nil
            pendingCharacteristicsGeneration = nil
            chars.removeAll()
            notifyState.removeAll()
            notifyErrors.removeAll()
            activeNotify.removeAll()
            pendingNotify.removeAll()
            pendingWriteGeneration = nil
            pendingWriteCharacteristic = nil
            firmwareChar = nil
            firmwareGeneration = nil
            return old
        }

        guard let old = old, old.state != .disconnected else { return }
        log("发现上一轮的残留连接，先断开")
        central.cancelPeripheralConnection(old)
        do {
            try await waitUntil(3) { old.state == .disconnected }
            log("残留连接已断开")
        } catch {
            log("残留连接 3 秒内没断开，先继续")
        }
    }

    /// 只接管此前按目标地址识别过的设备。
    private func adoptableConnected() -> CBPeripheral? {
        guard let wanted = preferredIdentifier else { return nil }
        return central.retrieveConnectedPeripherals(withServices: [Self.serviceUUID])
            .first { $0.identifier == wanted }
    }

    /// 彻底收摊：停扫描 + 断连接。丢弃这个 link 之前调用，
    /// 否则残留连接会一直占着设备（下次就扫不到广播了）。
    public func shutdown() {
        if readState() == .poweredOn { central.stopScan() }
        disconnect()
    }

    public func disconnect() {
        let p = lock.withLock { () -> CBPeripheral? in
            connectionGeneration &+= 1
            let p = peripheral
            peripheral = nil
            service = nil
            connected = false
            chars.removeAll()
            notifyState.removeAll()
            notifyErrors.removeAll()
            activeNotify.removeAll()
            pendingNotify.removeAll()
            pendingWriteGeneration = nil
            pendingWriteCharacteristic = nil
            pendingConnectGeneration = nil
            connectFailure = nil
            pendingServicesGeneration = nil
            pendingCharacteristicsGeneration = nil
            firmwareChar = nil
            firmwareGeneration = nil
            return p
        }
        if let p = p { central.cancelPeripheralConnection(p) }
    }

    public var isConnected: Bool { readConnected() }

    /// 读固件版本字符串（特征 0x0004 的 ASCII，如 "2.1.2_0073"）。读不到就返回 nil，不影响认证。
    public func readFirmware(timeout: TimeInterval = 4) async throws -> String? {
        guard let (p, generation, ch) = lock.withLock({ () -> (CBPeripheral, UInt64, CBCharacteristic?)? in
            guard let peripheral else { return nil }
            let generation = connectionGeneration
            firmwareValue = nil
            firmwareDone = false
            firmwareGeneration = generation
            return (peripheral, generation, firmwareChar)
        }) else { return nil }
        guard let ch = ch else { return nil }

        let started = lock.withLock { () -> Bool in
            guard connectionGeneration == generation, self.peripheral === p,
                  connected, firmwareChar === ch else { return false }
            p.readValue(for: ch)
            return true
        }
        guard started else { throw CancellationError() }
        do {
            try await waitUntil(timeout, generation: generation) { self.readFirmwareDone() }
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            return nil
        }
        guard isCurrent(generation, peripheral: p) else { return nil }
        let raw = lock.withLock { firmwareValue }
        guard let raw = raw, !raw.isEmpty else { return nil }
        var s = ""
        for b in raw {
            if b == 0 { break }
            if b >= 0x20 && b < 0x7F { s.append(Character(UnicodeScalar(b))) }
        }
        return s.isEmpty ? nil : s
    }

    private func readFirmwareDone() -> Bool { lock.lock(); defer { lock.unlock() }; return firmwareDone }

    // MARK: - MibleLink

    public func subscribe(_ channel: MibleChannel) async throws {
        guard let (p, ch, generation) = linkTarget(channel) else {
            if characteristic(channel) == nil { throw CBLinkError.characteristicMissing(name(of: channel)) }
            throw CBLinkError.connectFailed("还没连上")
        }

        if ch.properties.contains(.notify) || ch.properties.contains(.indicate) {
            let started = lock.withLock { () -> Bool in
                guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }
                notifyState[channel] = false
                notifyErrors.removeValue(forKey: channel)
                pendingNotify[channel] = (generation, ch)
                p.setNotifyValue(true, for: ch)
                return true
            }
            guard started else { throw CancellationError() }
            do {
                try await waitUntil(5, generation: generation) { !self.readNotifyPending(channel) }
            } catch {
                cancelNotify(channel, generation: generation, peripheral: p, characteristic: ch)
                throw error
            }
            guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
            if let error = readNotifyError(channel) { throw CBLinkError.writeFailed(error) }
            guard readNotify(channel) else { throw CBLinkError.writeFailed("订阅没有生效") }
        }
    }

    public func unsubscribe(_ channel: MibleChannel) async throws {
        guard let (p, ch, generation) = linkTarget(channel) else { return }
        let started = lock.withLock { () -> Bool in
            guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }
            notifyState[channel] = false
            activeNotify.removeValue(forKey: channel)
            notifyErrors.removeValue(forKey: channel)
            pendingNotify[channel] = (generation, ch)
            p.setNotifyValue(false, for: ch)
            return true
        }
        guard started else { throw CancellationError() }
        do {
            try await waitUntil(5, generation: generation) { !self.readNotifyPending(channel) }
        } catch {
            cancelNotify(channel, generation: generation, peripheral: p, characteristic: ch)
            throw error
        }
        guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
        if let error = readNotifyError(channel) { throw CBLinkError.writeFailed(error) }
        guard !readNotify(channel) else { throw CBLinkError.writeFailed("取消订阅没有生效") }
    }

    public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws {
        guard let (p, ch, generation) = linkTarget(channel) else {
            if characteristic(channel) == nil { throw CBLinkError.characteristicMissing(name(of: channel)) }
            throw CBLinkError.connectFailed("连接已失效")
        }

        let type: CBCharacteristicWriteType = ch.properties.contains(.write) ? .withResponse : .withoutResponse
        let limit = max(20, p.maximumWriteValueLength(for: type))
        var offset = 0
        while offset < data.count {
            let n = min(limit, data.count - offset)
            let chunk = Data(data[offset..<(offset + n)])
            let started = lock.withLock { () -> Bool in
                guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }
                pendingWriteGeneration = generation
                pendingWriteCharacteristic = ch
                writeDone = 0
                writeErrors.removeAll()
                p.writeValue(chunk, for: ch, type: type)
                return true
            }
            guard started else { throw CancellationError() }
            if type == .withResponse {
                do {
                    try await waitUntil(4, generation: generation) { self.readWriteDone() > 0 }
                } catch is CancellationError {
                    lock.withLock {
                        if pendingWriteGeneration == generation && pendingWriteCharacteristic === ch {
                            pendingWriteGeneration = nil
                            pendingWriteCharacteristic = nil
                        }
                    }
                    throw CancellationError()
                } catch {
                    let shouldDisconnect = lock.withLock { () -> Bool in
                        guard connectionGeneration == generation && pendingWriteGeneration == generation
                            && pendingWriteCharacteristic === ch else { return false }
                        connectionGeneration &+= 1
                        connected = false
                        pendingWriteGeneration = nil
                        pendingWriteCharacteristic = nil
                        return true
                    }
                    if shouldDisconnect { central.cancelPeripheralConnection(p) }
                    throw error
                }
                guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
                let errs = lock.withLock { () -> [String] in
                    let errs = writeErrors
                    if pendingWriteGeneration == generation && pendingWriteCharacteristic === ch {
                        pendingWriteGeneration = nil
                        pendingWriteCharacteristic = nil
                    }
                    return errs
                }
                if let e = errs.first { throw CBLinkError.writeFailed(e) }
            } else {
                // 无响应写要自己限速，否则设备端会丢包
                try await Task.sleep(nanoseconds: 20_000_000)
                guard isCurrent(generation, peripheral: p) else { throw CancellationError() }
            }
            offset += n
        }
    }

    // MARK: - 状态读取（都带锁）

    private func readState() -> CBManagerState { lock.lock(); defer { lock.unlock() }; return centralState }
    private func isCurrent(_ generation: UInt64, peripheral: CBPeripheral? = nil) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return connectionGeneration == generation && (peripheral == nil || self.peripheral === peripheral)
    }
    private func readFound() -> CBPeripheral? { lock.lock(); defer { lock.unlock() }; return found }
    private func readConnected() -> Bool { lock.lock(); defer { lock.unlock() }; return connected }
    private func readServicesDiscovered() -> Bool { lock.lock(); defer { lock.unlock() }; return servicesDiscovered }
    private func readCharsDiscovered() -> Bool { lock.lock(); defer { lock.unlock() }; return charsDiscovered }
    private func readService() -> CBService? { lock.lock(); defer { lock.unlock() }; return service }
    private func readNotify(_ ch: MibleChannel) -> Bool { lock.lock(); defer { lock.unlock() }; return notifyState[ch] ?? false }
    private func readNotifyPending(_ ch: MibleChannel) -> Bool { lock.lock(); defer { lock.unlock() }; return pendingNotify[ch] != nil }
    private func readNotifyError(_ ch: MibleChannel) -> String? { lock.lock(); defer { lock.unlock() }; return notifyErrors.removeValue(forKey: ch) }
    private func readWriteDone() -> Int { lock.lock(); defer { lock.unlock() }; return writeDone }
    private func characteristic(_ ch: MibleChannel) -> CBCharacteristic? {
        lock.lock(); defer { lock.unlock() }; return chars[ch]
    }
    private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)? {
        lock.withLock {
            guard connected, let peripheral, let characteristic = chars[channel] else { return nil }
            return (peripheral, characteristic, connectionGeneration)
        }
    }
    private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral,
                              characteristic: CBCharacteristic) {
        lock.withLock {
            guard connectionGeneration == generation, self.peripheral === peripheral,
                  chars[channel] === characteristic else { return }
            let wasActive = activeNotify[channel]?.characteristic === characteristic
                || pendingNotify[channel]?.characteristic === characteristic
            pendingNotify.removeValue(forKey: channel)
            notifyState[channel] = false
            activeNotify.removeValue(forKey: channel)
            if wasActive { peripheral.setNotifyValue(false, for: characteristic) }
        }
    }
    private func readCharNames() -> String {
        lock.lock(); defer { lock.unlock() }
        return chars.keys.sorted { $0.rawValue < $1.rawValue }.map { name(of: $0) }.joined(separator: ",")
    }

    private func waitUntil(_ seconds: TimeInterval, generation: UInt64? = nil,
                           _ cond: @escaping () -> Bool) async throws {
        let deadline = ProcessInfo.processInfo.systemUptime + seconds
        while ProcessInfo.processInfo.systemUptime < deadline {
            try Task.checkCancellation()
            if let generation, readConnectionGeneration() != generation { throw CancellationError() }
            if cond() { return }
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        throw CBLinkError.timeout("等了 \(Int(seconds)) 秒")
    }

    private func readConnectionGeneration() -> UInt64 { lock.lock(); defer { lock.unlock() }; return connectionGeneration }
    private func readConnectFailure() -> String? { lock.lock(); defer { lock.unlock() }; return connectFailure }

    private func log(_ s: String) { onLog?(s) }

    private func name(of ch: MibleChannel) -> String {
        switch ch {
        case .deviceInfo: return "DeviceInfo(0x001c)"
        case .authCtrl: return "AuthCtrl(0x0010)"
        case .authData: return "AuthData(0x0019)"
        case .cmdSend: return "CmdSend(0x001a)"
        case .cmdRecv: return "CmdRecv(0x001b)"
        }
    }

}

extension CBMibleLink: CBCentralManagerDelegate {
    public func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let disconnected = lock.withLock { () -> Bool in
            let lostBluetooth = centralState == .poweredOn && central.state != .poweredOn
            let wasConnected = connected
            centralState = central.state
            if lostBluetooth {
                connectionGeneration &+= 1
                connected = false
                service = nil
                servicesDiscovered = false
                charsDiscovered = false
                chars.removeAll()
                notifyState.removeAll()
                notifyErrors.removeAll()
                activeNotify.removeAll()
                pendingNotify.removeAll()
                pendingWriteGeneration = nil
                pendingWriteCharacteristic = nil
                pendingConnectGeneration = nil
                connectFailure = "蓝牙状态已改变"
                pendingServicesGeneration = nil
                pendingCharacteristicsGeneration = nil
                firmwareChar = nil
                firmwareGeneration = nil
            }
            return lostBluetooth && wasConnected
        }
        log("central state=\(central.state.rawValue)")
        if disconnected { onDisconnect?("蓝牙状态已改变") }
    }

    public func centralManager(_ central: CBCentralManager,
                               didDiscover peripheral: CBPeripheral,
                               advertisementData: [String: Any],
                               rssi RSSI: NSNumber) {
        guard let sd = advertisementData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data] else { return }
        var adv: MiBeaconAdvertisement?
        for (_, data) in sd {
            if let parsed = MiBeaconAdvertisement.parse(serviceData: data) { adv = parsed; break }
        }
        guard let a = adv else { return }

        lock.lock()
        let target = targetMAC
        var hit = false
        if a.mac == target {
            found = peripheral
            hit = true
        }
        lock.unlock()

        if hit {
            log("命中目标设备 product=0x\(String(format: "%04X", a.productId)) rssi=\(RSSI.intValue)")
        }
    }

    public func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        let accepted = lock.withLock { () -> Bool in
            guard self.peripheral === peripheral, peripheral.state == .connected,
                  pendingConnectGeneration == connectionGeneration else { return false }
            pendingConnectGeneration = nil
            connectFailure = nil
            connected = true
            return true
        }
        guard accepted else { return }
        log("didConnect")
    }

    public func centralManager(_ central: CBCentralManager,
                               didFailToConnect peripheral: CBPeripheral, error: Error?) {
        let accepted = lock.withLock { () -> Bool in
            guard self.peripheral === peripheral, peripheral.state != .connected,
                  pendingConnectGeneration == connectionGeneration else { return false }
            pendingConnectGeneration = nil
            connected = false
            connectFailure = error.map(Self.errorSummary) ?? "连接失败"
            return true
        }
        guard accepted else { return }
        log("didFailToConnect \(error.map(Self.errorSummary) ?? "")")
    }

    public func centralManager(_ central: CBCentralManager,
                               didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        guard peripheral.state == .disconnected else { return }
        let accepted = lock.withLock { () -> Bool in
            guard self.peripheral === peripheral, pendingConnectGeneration != connectionGeneration else { return false }
            connectionGeneration &+= 1
            connected = false
            service = nil
            servicesDiscovered = false
            charsDiscovered = false
            chars.removeAll()
            notifyState.removeAll()
            notifyErrors.removeAll()
            activeNotify.removeAll()
            pendingNotify.removeAll()
            pendingWriteGeneration = nil
            pendingWriteCharacteristic = nil
            pendingConnectGeneration = nil
            connectFailure = nil
            pendingServicesGeneration = nil
            pendingCharacteristicsGeneration = nil
            firmwareChar = nil
            firmwareGeneration = nil
            return true
        }
        guard accepted else { return }
        let why = error.map(Self.errorSummary) ?? "设备主动断开"
        log("didDisconnect \(why)")
        onDisconnect?(why)
    }
}

extension CBMibleLink: CBPeripheralDelegate {
    public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        let accepted = lock.withLock { () -> Bool in
            guard self.peripheral === peripheral, connected,
                  pendingServicesGeneration == connectionGeneration else { return false }
            pendingServicesGeneration = nil
            service = peripheral.services?.first { $0.uuid == Self.serviceUUID }
            servicesDiscovered = true
            return true
        }
        guard accepted else { return }
        if let e = error { log("didDiscoverServices error \(Self.errorSummary(e))") }
    }

    public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        let generation = lock.withLock { () -> UInt64? in
            guard self.peripheral === peripheral, connected, self.service === service,
                  pendingCharacteristicsGeneration == connectionGeneration else { return nil }
            pendingCharacteristicsGeneration = nil
            return connectionGeneration
        }
        guard let generation else { return }
        var mapped: [MibleChannel: CBCharacteristic] = [:]
        var fw: CBCharacteristic?
        for ch in service.characteristics ?? [] {
            for candidate in MibleChannel.allCases where ch.uuid == CBUUID(string: shortUUID(candidate)) {
                mapped[candidate] = ch
            }
            if ch.uuid == CBUUID(string: "0004") { fw = ch }
        }
        let accepted = lock.withLock { () -> Bool in
            guard connectionGeneration == generation, self.peripheral === peripheral, self.service === service else {
                return false
            }
            chars = mapped
            firmwareChar = fw
            charsDiscovered = true
            return true
        }
        guard accepted else { return }
        if let e = error { log("didDiscoverCharacteristics error \(Self.errorSummary(e))") }
    }

    private func shortUUID(_ ch: MibleChannel) -> String {
        let v = ch.rawValue
        return String(format: "%04X", v)
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        guard let ch = channel(of: characteristic) else { return }
        lock.lock()
        guard self.peripheral === peripheral,
              let pending = pendingNotify[ch],
              pending.generation == connectionGeneration,
              pending.characteristic === characteristic else { lock.unlock(); return }
        notifyState[ch] = (error == nil && characteristic.isNotifying)
        notifyErrors[ch] = error.map(Self.errorSummary)
        if error == nil && characteristic.isNotifying {
            activeNotify[ch] = (connectionGeneration, characteristic)
        } else {
            activeNotify.removeValue(forKey: ch)
        }
        pendingNotify.removeValue(forKey: ch)
        lock.unlock()
        if let e = error { log("订阅 \(name(of: ch)) 失败 \(Self.errorSummary(e))") }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard error == nil, let data = characteristic.value else { return }

        let values = lock.withLock { () -> (UInt64, CBCharacteristic?, UInt64?)? in
            guard self.peripheral === peripheral, connected else { return nil }
            return (connectionGeneration, firmwareChar, firmwareGeneration)
        }
        guard let (generation, fw, fwGeneration) = values else { return }
        if let fw = fw, fw === characteristic, fwGeneration == generation {
            lock.withLock {
                guard self.peripheral === peripheral, connectionGeneration == generation else { return }
                firmwareValue = [UInt8](data)
                firmwareDone = true
            }
            return
        }
        guard let ch = channel(of: characteristic) else { return }
        let active = lock.withLock { activeNotify[ch] }
        guard active?.generation == generation, active?.characteristic === characteristic else { return }
        onNotification?(ch, [UInt8](data))
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        lock.lock()
        guard self.peripheral === peripheral,
              pendingWriteGeneration == connectionGeneration,
              pendingWriteCharacteristic === characteristic else { lock.unlock(); return }
        writeDone += 1
        if let e = error { writeErrors.append(Self.errorSummary(e)) }
        lock.unlock()
    }

    private static func errorSummary(_ error: Error) -> String {
        let value = error as NSError
        return "\(value.domain) (\(value.code))"
    }

    private func channel(of characteristic: CBCharacteristic) -> MibleChannel? {
        lock.lock(); defer { lock.unlock() }
        for (ch, c) in chars where c === characteristic { return ch }
        return nil
    }
}
#endif
