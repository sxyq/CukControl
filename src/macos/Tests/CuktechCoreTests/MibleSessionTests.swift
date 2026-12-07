import XCTest
@testable import CuktechCore

/// 一个按协议脚本回应的假设备：不碰蓝牙，纯粹验证会话状态机与加解密。
/// 认证流程的每一步都对应 Windows 版 MibleSession.cs 里等待的那一帧。
final class FakeDeviceLink: MibleLink, @unchecked Sendable {
    let token: [UInt8]
    weak var session: MibleSession?
    private(set) var subscribed: Set<MibleChannel> = []

    var randKey: [UInt8] = (0..<16).map { UInt8(0x10 + $0) }
    var devRandom: [UInt8] = (0..<16).map { UInt8(0x40 + $0) }
    var portValue: [UInt8] = [0x01, 0x0A, 0x19, 0xC9]

    private var devKey: [UInt8] = []
    private var appKey: [UInt8] = []
    private var devIv: [UInt8] = []
    private var appIv: [UInt8] = []
    private var devIt: UInt32 = 0
    private(set) var authResultSent = false
    var wrongSequenceBeforeResponse = false
    var wrongTypeBeforeResponse = false
    var setReturnsGetResult = false
    var setResultField: UInt16?
    var lateResponseDelay: TimeInterval?
    var suppressResponse = false
    var incompleteMultiFrameResponse = false
    private var pendingResponseFrame: [UInt8]?

    init(token: [UInt8]) { self.token = token }

    // MARK: - MibleLink

    func subscribe(_ channel: MibleChannel) async throws { subscribed.insert(channel) }
    func unsubscribe(_ channel: MibleChannel) async throws { subscribed.remove(channel) }

    func write(_ channel: MibleChannel, _ data: [UInt8]) async throws {
        switch channel {
        case .authCtrl:
            if data == [0xA4] {
                emit(.authData, [0x00, 0x00, 0x04, 0x01])
            }
        case .authData:
            if data.count == 4 && data[2] == 0x05 {
                emit(.authData, [0x00, 0x00, 0x04, 0x01] + [UInt8](repeating: 0xF2, count: 236))
            } else if data == [0x00, 0x00, 0x00, 0x0B, 0x01, 0x00] {
                emit(.authData, [0x00, 0x00, 0x01, 0x01])
            } else if data.count == 18 && data[0] == 0x01 && data[1] == 0x00 {
                randKey = Array(data[2...])
                deriveKeys()
                emit(.authData, [0x00, 0x00, 0x01, 0x00])
                emit(.authData, [0x00, 0x00, 0x02, 0x01] + devRandom)
                emit(.authData, [0x00, 0x00, 0x02, 0x01] + MibleCrypto.hmacSHA256(key: devKey, message: devRandom + randKey))
            } else if data == [0x00, 0x00, 0x00, 0x0A, 0x01, 0x00] {
                emit(.authData, [0x00, 0x00, 0x01, 0x01])
            } else if data.count == 34 && data[0] == 0x01 && data[1] == 0x00 {
                emit(.authData, [0x00, 0x00, 0x01, 0x00])
                emit(.authCtrl, [0x21])
                authResultSent = true
            }
        case .cmdSend:
            if data == [0x00, 0x00, 0x00, 0x00, 0x01, 0x00] {
                emit(.cmdSend, [0x00, 0x00, 0x01, 0x01])
            } else if data.count > 2 && data[0] == 0x01 && data[1] == 0x00 {
                emit(.cmdSend, [0x00, 0x00, 0x01, 0x00])
                handleCommand(Array(data[2...]))
            }
        case .cmdRecv where data == [0x00, 0x00, 0x01, 0x01]:
            if let frame = pendingResponseFrame {
                pendingResponseFrame = nil
                emit(.cmdRecv, [0x00, 0x00] + frame)
            }
        default:
            break
        }
    }

    // MARK: - 设备侧

    private func emit(_ channel: MibleChannel, _ data: [UInt8]) {
        session?.handleNotification(channel, data)
    }

    private func deriveKeys() {
        let salt = randKey + devRandom
        let derived = MibleCrypto.hkdfSHA256(ikm: token, salt: salt, info: "mible-login-info", outputByteCount: 64)
        devKey = Array(derived[0..<16])
        appKey = Array(derived[16..<32])
        devIv = Array(derived[32..<36])
        appIv = Array(derived[36..<40])
    }

    private func handleCommand(_ encrypted: [UInt8]) {
        guard encrypted.count >= 6 else { return }
        let it = UInt32(encrypted[0]) | (UInt32(encrypted[1]) << 8)
        let nonce = appIv + [0, 0, 0, 0] + [UInt8(it & 0xFF), UInt8((it >> 8) & 0xFF), UInt8((it >> 16) & 0xFF), UInt8((it >> 24) & 0xFF)]
        let body = Array(encrypted[2...])
        let ct = Array(body[0..<(body.count - 4)])
        let tag = Array(body[(body.count - 4)...])
        guard let pt = try? AESCCM.open(key: appKey, nonce: nonce, ciphertext: ct, tag: tag, aad: []),
              let req = MiotCodec.parse(pt) else { return }

        // 响应帧：GET (0x02) 返回 op=0x03，pt[9...10] 是零错误码，UINT32 wire type 为 0x50；SET 返回无值 ACK。
        let isSet = req.opcode == MiotCodec.opSet
        let setResult = isSet ? setResultField : nil
        let returnsValue = !isSet || setReturnsGetResult || setResult != nil
        var resp = [UInt8](repeating: 0, count: returnsValue ? 13 + portValue.count : 11)
        resp[0] = UInt8(resp.count & 0xFF)
        resp[1] = 0x20
        resp[2] = req.seq
        resp[4] = setResult != nil ? 0x04 : returnsValue ? 0x03 : 0x01
        resp[5] = 0x01
        resp[6] = req.siid
        resp[7] = UInt8(truncatingIfNeeded: req.piid)
        resp[8] = UInt8(truncatingIfNeeded: req.piid >> 8)
        if let setResult {
            resp[9] = UInt8((setResult >> 8) & 0xFF)
            resp[10] = UInt8(setResult & 0xFF)
            setResultField = nil
        }
        if returnsValue {
            resp[11] = UInt8(portValue.count & 0xFF)
            resp[12] = 0x50
            for (i, b) in portValue.enumerated() { resp[13 + i] = b }
        }

        guard !suppressResponse else { return }
        if wrongTypeBeforeResponse && !isSet {
            var ack = [UInt8](repeating: 0, count: 11)
            ack[0] = 11
            ack[1] = 0x20
            ack[2] = req.seq
            ack[4] = 0x01
            ack[5] = 1
            ack[6] = req.siid
            ack[7] = UInt8(truncatingIfNeeded: req.piid)
            ack[8] = UInt8(truncatingIfNeeded: req.piid >> 8)
            emitMiot(ack)
            wrongTypeBeforeResponse = false
        }
        if wrongSequenceBeforeResponse {
            var stale = resp
            stale[2] &+= 1
            emitMiot(stale)
            wrongSequenceBeforeResponse = false
        }
        if let delay = lateResponseDelay, let packet = miotPacket(resp) {
            lateResponseDelay = nil
            let receiver = session
            Task {
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                receiver?.handleNotification(.cmdRecv, packet)
            }
        } else {
            emitMiot(resp)
        }
    }

    private func emitMiot(_ plaintext: [UInt8]) {
        guard let packet = miotPacket(plaintext) else { return }
        if incompleteMultiFrameResponse {
            incompleteMultiFrameResponse = false
            let encrypted = Array(packet.dropFirst(4))
            pendingResponseFrame = Array(encrypted.prefix(max(1, encrypted.count / 2)))
            emit(.cmdRecv, [0x00, 0x00, 0x00, 0x01, 0x02, 0x00])
        } else {
            emit(.cmdRecv, packet)
        }
    }

    func emitPortPush() {
        var push = [UInt8](repeating: 0, count: 11 + portValue.count)
        push[0] = UInt8(push.count)
        push[1] = 0x20
        push[2] = 0x0D
        push[4] = 0x04
        push[5] = 0x01
        push[6] = 0x02
        push[7] = 0x01
        push[9] = UInt8(portValue.count)
        push[10] = 0x50
        push.replaceSubrange(11..<push.count, with: portValue)
        emitMiot(push)
    }

    func emitEmptyPortSwitchPush() {
        emitMiot([11, 0x20, 0x0D, 0, 0x04, 1, 2, 16, 0, 0, 0])
    }

    private func miotPacket(_ plaintext: [UInt8]) -> [UInt8]? {
        let devNonce = devIv + [0, 0, 0, 0] + [UInt8(devIt & 0xFF), UInt8((devIt >> 8) & 0xFF), UInt8((devIt >> 16) & 0xFF), UInt8((devIt >> 24) & 0xFF)]
        guard let (out, tagOut) = try? AESCCM.seal(key: devKey, nonce: devNonce, plaintext: plaintext, aad: [], tagLength: 4) else { return nil }
        devIt += 1
        return [0x00, 0x00, 0x02, 0x01, UInt8((devIt - 1) & 0xFF), UInt8(((devIt - 1) >> 8) & 0xFF)] + out + tagOut
    }
}

final class MibleSessionTests: XCTestCase {

    private let token: [UInt8] = Array(0x00...0x0B)

    func testFullAuthAndGet() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session

        try await session.authenticate()
        XCTAssertTrue(session.authenticated)
        XCTAssertTrue(link.authResultSent)

        let msg = try await session.sendCommand(siid: 2, piid: 1, timeout: 3.0)
        XCTAssertNotNil(msg)
        XCTAssertEqual(msg?.opcode, 0x03)
        XCTAssertEqual(msg?.siid, 2)
        XCTAssertEqual(msg?.piid, 1)

        let port = PortData.parse(msg?.valueBytes)
        XCTAssertEqual(port?.voltage ?? 0, 20.1, accuracy: 0.0001)
        XCTAssertEqual(port?.current ?? 0, 2.5, accuracy: 0.0001)
        XCTAssertEqual(port?.power ?? 0, 50.2, accuracy: 0.0001)
    }

    func testPortPushIsParsedAndDeliveredWhileReading() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()

        var pushed: MiotMessage?
        session.onPush = { pushed = $0 }
        link.emitPortPush()
        _ = try await session.sendCommand(siid: 2, piid: 16, timeout: 3)

        XCTAssertEqual(pushed?.opcode, 0x04)
        XCTAssertEqual(pushed?.typeId, 5)
        XCTAssertEqual(pushed?.valueBytes, link.portValue)
    }

    func testEmptyPortSwitchPushIsDeliveredWhileReading() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()

        var pushed: MiotMessage?
        session.onPush = { pushed = $0 }
        link.emitEmptyPortSwitchPush()
        let result = try await session.sendCommand(siid: 2, piid: 16, timeout: 3)

        XCTAssertEqual(result?.isGetResult, true)
        XCTAssertTrue(pushed?.isPush == true)
        XCTAssertEqual(pushed?.siid, 2)
        XCTAssertEqual(pushed?.piid, 16)
        XCTAssertTrue(pushed?.valueBytes.isEmpty == true)
    }

    func testWrongTokenFailsAtDeviceHmac() async throws {
        // 设备用真 token 算 HMAC，我方用错 token 派生密钥 → 设备 HMAC 校验必须失败
        let link = FakeDeviceLink(token: token)
        var badToken = token
        badToken[0] = 0xFF
        let session = try MibleSession(link: link, token: badToken)
        link.session = session

        do {
            try await session.authenticate()
            XCTFail("错误 token 应该失败")
        } catch let e as MibleError {
            if case .authentication(let text) = e {
                XCTAssertTrue(text.contains("设备 HMAC 校验失败"), text)
            } else {
                XCTFail("错误类型：\(e)")
            }
        }
        XCTAssertFalse(session.authenticated)
    }

    func testBadTokenLengthRejected() {
        let link = FakeDeviceLink(token: token)
        XCTAssertThrowsError(try MibleSession(link: link, token: [1, 2, 3]))
    }

    func testSetAckReturnsImmediatelyWithoutOneSecondWait() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session

        try await session.authenticate()
        let start = Date()
        let ack = try await session.sendCommand(siid: 2, piid: 5, value: 3, timeout: 4.0)
        let elapsed = Date().timeIntervalSince(start)
        XCTAssertNotNil(ack)
        XCTAssertEqual(ack?.isSetAck, true)
        XCTAssertLessThan(elapsed, 0.3)
    }

    func testSetDoesNotAcceptGetResultAsAcknowledgement() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()
        link.setReturnsGetResult = true

        let result = try await session.sendCommand(siid: 2, piid: 5, value: 3, timeout: 0.12)
        XCTAssertNil(result)
    }

    func testSetResultIsNotDeliveredAsPushOrGetError() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()
        link.setResultField = 0x0110
        var pushed = false
        session.onPush = { _ in pushed = true }

        let result = try await session.sendCommand(siid: 2, piid: 5, value: 3, timeout: 3)

        XCTAssertEqual(result?.opcode, 0x04)
        XCTAssertEqual(result?.errorCode, 0)
        XCTAssertTrue(result?.isSetResult == true)
        XCTAssertFalse(result?.isPush == true)
        XCTAssertFalse(pushed)
    }

    func testLateResponseDoesNotSatisfyTheNextCommand() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()
        link.lateResponseDelay = 0.15

        let expired = try await session.sendCommand(siid: 2, piid: 1, timeout: 0.04)
        XCTAssertNil(expired)
        let current = try await session.sendCommand(siid: 2, piid: 1, timeout: 1)
        XCTAssertEqual(current?.seq, 2)
        try await Task.sleep(nanoseconds: 200_000_000)
        let next = try await session.sendCommand(siid: 2, piid: 1, timeout: 1)
        XCTAssertEqual(next?.seq, 3)
    }

    func testMultiFrameReadRespectsCommandDeadline() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()
        link.incompleteMultiFrameResponse = true

        let started = ProcessInfo.processInfo.systemUptime
        let result = try await session.sendCommand(siid: 2, piid: 1, timeout: 0.12)

        XCTAssertNil(result)
        XCTAssertLessThan(ProcessInfo.processInfo.systemUptime - started, 1.0)
    }

    func testIgnoresWrongSequenceAndResponseType() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()
        link.wrongSequenceBeforeResponse = true
        link.wrongTypeBeforeResponse = true

        let message = try await session.sendCommand(siid: 2, piid: 1, timeout: 3)
        XCTAssertEqual(message?.seq, 1)
        XCTAssertEqual(message?.isGetResult, true)
    }

    func testBadTagDoesNotAdvanceDeviceCounter() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()

        session.handleNotification(.cmdRecv, [0, 0, 2, 1, 0xFF, 0xFF, 0, 0, 0, 0])
        let message = try await session.sendCommand(siid: 2, piid: 1, timeout: 3)
        XCTAssertEqual(message?.isGetResult, true)
        XCTAssertEqual(message?.seq, 1)
    }

    func testCancelledReadReleasesCommandMutex() async throws {
        let link = FakeDeviceLink(token: token)
        let session = try MibleSession(link: link, token: token)
        link.session = session
        try await session.authenticate()
        link.suppressResponse = true

        let task = Task { try await session.sendCommand(siid: 2, piid: 1, timeout: 30) }
        try await Task.sleep(nanoseconds: 50_000_000)
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("已取消的读取应退出")
        } catch is CancellationError {
        }

        link.suppressResponse = false
        let message = try await session.sendCommand(siid: 2, piid: 1, timeout: 3)
        XCTAssertEqual(message?.isGetResult, true)
    }

    func testCancelledReadPreservesQueuedNotification() async throws {
        let queue = NotifyQueue()
        queue.push([0x01])
        let task = Task { try await queue.read(timeout: 1) }
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("已取消的读取应退出")
        } catch is CancellationError {
        }
        let queued = try await queue.read(timeout: 0)
        XCTAssertEqual(queued, [0x01])
    }

    func testCancelledMutexWaiterDoesNotBlockFollowingWaiter() async throws {
        let mutex = AsyncCommandMutex()
        try await mutex.acquire()
        let waiter = Task { try await mutex.acquire() }
        try await Task.sleep(nanoseconds: 10_000_000)
        waiter.cancel()
        do {
            try await waiter.value
            XCTFail("已取消的等待者应退出")
        } catch is CancellationError {
        }
        mutex.release()
        try await mutex.acquire()
        mutex.release()
    }

    func testAsyncCommandMutexSerializesConcurrentCallers() async throws {
        let mutex = AsyncCommandMutex()
        final class Counter: @unchecked Sendable {
            private let lock = NSLock()
            var active = 0
            var maxObserved = 0
            func enter() {
                lock.lock()
                active += 1
                maxObserved = max(maxObserved, active)
                lock.unlock()
            }
            func exit() {
                lock.lock()
                active -= 1
                lock.unlock()
            }
        }
        let counter = Counter()

        try await withThrowingTaskGroup(of: Void.self) { group in
            for _ in 0..<8 {
                group.addTask {
                    try await mutex.acquire()
                    defer {
                        counter.exit()
                        mutex.release()
                    }
                    counter.enter()
                    try await Task.sleep(nanoseconds: 10_000_000)
                }
            }
            try await group.waitForAll()
        }
        XCTAssertEqual(counter.maxObserved, 1)
    }
}
