import Foundation

/// MIoT BLE 的五条 GATT 通道，对应服务 0xFE95 下的特征。
public enum MibleChannel: UInt16, CaseIterable, Sendable {
    case deviceInfo = 0x001c
    case authCtrl   = 0x0010
    case authData   = 0x0019
    case cmdSend    = 0x001a
    case cmdRecv    = 0x001b
}

/// 传输层抽象：把 CoreBluetooth 与测试桩隔离开。
/// 只做「写」和「订阅」，收到的通知由实现方交给 MibleSession.handleNotification。
public protocol MibleLink: AnyObject, Sendable {
    func write(_ channel: MibleChannel, _ data: [UInt8]) async throws
    func subscribe(_ channel: MibleChannel) async throws
    func unsubscribe(_ channel: MibleChannel) async throws
}

/// 解析后的 MiOT/Spec 响应帧。
public struct MiotMessage: Sendable, Equatable {
    public var raw: [UInt8] = []
    /// pt[4]: 0x01 = SET ACK, 0x03 = GET 结果, 0x04 = SET 结果或主动推送
    public var opcode: UInt8 = 0
    public var seq: UInt8 = 0
    public var siid: UInt8 = 0
    public var piid: UInt16 = 0
    /// GET Result 的设备错误码；SET Result 的对应字节不作为拒绝标志。
    public var errorCode: Int = 0
    public var valueLength: Int = 0
    public var typeId: UInt8 = 0
    public var valueBytes: [UInt8] = []

    public init() {}
    public init(raw: [UInt8], opcode: UInt8, seq: UInt8, siid: UInt8, piid: UInt16,
                errorCode: Int = 0, valueLength: Int = 0, typeId: UInt8 = 0, valueBytes: [UInt8] = []) {
        self.raw = raw
        self.opcode = opcode
        self.seq = seq
        self.siid = siid
        self.piid = piid
        self.errorCode = errorCode
        self.valueLength = valueLength
        self.typeId = typeId
        self.valueBytes = valueBytes
    }

    public var isPush: Bool {
        opcode == 0x04 && (raw.count == 11 + valueLength
            || (siid == 2 && piid == 16 && raw.count == 11 && valueLength == 0 && typeId == 0))
    }
    public var isSetResult: Bool { opcode == 0x04 && !isPush }
    public var isSetAck: Bool { opcode == 0x01 }
    public var isGetResult: Bool { opcode == 0x03 }

    /// 长度 >= 4 按 LE u32 取值，2 字节 LE u16，单字节直取，空的返回 nil。
    public var uintValue: UInt32? {
        switch valueBytes.count {
        case 0: return nil
        case 1: return UInt32(valueBytes[0])
        case 2: return UInt32(valueBytes[0]) | (UInt32(valueBytes[1]) << 8)
        case 4:
            return UInt32(valueBytes[0])
                | (UInt32(valueBytes[1]) << 8)
                | (UInt32(valueBytes[2]) << 16)
                | (UInt32(valueBytes[3]) << 24)
        default: return nil
        }
    }
}

/// MiOT TLV 编解码。帧格式（对齐米家 SpecWriteChannelManager）：
///   [total_len][0x20][seq][0x00][opcode][0x01][siid][piid_lo][piid_hi][tl_lo][tl_hi][value...]
///   total_len = 11 + value.count，tl = (type_id << 12) | value.count
///   type_id: 1=UINT8, 3=UINT16, 5=UINT32
public enum MiotCodec {
    public static let opSet: UInt8 = 0x00
    public static let opGet: UInt8 = 0x02

    public static func buildCommand(seq: UInt8, siid: UInt8, piid: UInt16, value: UInt32?) -> [UInt8] {
        let opcode: UInt8
        let typeId: UInt8
        let valueBytes: [UInt8]

        if let v = value {
            opcode = opSet
            if v <= 0xFF {
                typeId = 1
                valueBytes = [UInt8(v & 0xFF)]
            } else {
                typeId = 5
                valueBytes = [UInt8(v & 0xFF), UInt8((v >> 8) & 0xFF), UInt8((v >> 16) & 0xFF), UInt8((v >> 24) & 0xFF)]
            }
        } else {
            opcode = opGet
            typeId = 1
            valueBytes = [0x00]
        }

        let byteLen = valueBytes.count
        let tl = (Int(typeId) << 12) | byteLen
        let totalLen = 11 + byteLen

        var frame = [UInt8](repeating: 0, count: 11 + byteLen)
        frame[0] = UInt8(totalLen & 0xFF)
        frame[1] = 0x20
        frame[2] = seq
        frame[3] = 0x00
        frame[4] = opcode
        frame[5] = 0x01
        frame[6] = siid
        frame[7] = UInt8(piid & 0xFF)
        frame[8] = UInt8((piid >> 8) & 0xFF)
        frame[9] = UInt8(tl & 0xFF)
        frame[10] = UInt8((tl >> 8) & 0xFF)
        for (i, b) in valueBytes.enumerated() { frame[11 + i] = b }
        return frame
    }

    public static func parse(_ pt: [UInt8]) -> MiotMessage? {
        guard pt.count >= 9, Int(pt[0]) == pt.count,
              pt[1] == 0x20, pt[3] == 0, pt[5] == 1 else { return nil }

        let opcode = pt[4]
        let seq = pt[2]
        let siid = pt[6]
        let piid = UInt16(pt[7]) | (UInt16(pt[8]) << 8)

        switch opcode {
        case opSet, opGet:
            guard pt.count >= 12 else { return nil }
            let tl = UInt16(pt[9]) | (UInt16(pt[10]) << 8)
            let length = Int(tl & 0x0FFF)
            let type = UInt8(tl >> 12)
            guard pt.count == 11 + length, Self.hasValidCommandValue(type: type, length: length) else { return nil }
            return MiotMessage(raw: pt, opcode: opcode, seq: seq, siid: siid, piid: piid,
                               valueLength: length, typeId: type, valueBytes: Array(pt[11...]))

        case 0x01:
            guard pt.count == 11 else { return nil }
            return MiotMessage(raw: pt, opcode: opcode, seq: seq, siid: siid, piid: piid)

        case 0x04:
            guard pt.count >= 11 else { return nil }
            let tl = UInt16(pt[9]) | (UInt16(pt[10]) << 8)
            let length = Int(tl & 0x0FFF)
            let type = UInt8(tl >> 12)
            if pt.count == 11, siid == 2, piid == 16, tl == 0 {
                return MiotMessage(raw: pt, opcode: opcode, seq: seq, siid: siid, piid: piid)
            }
            if pt.count == 11 + length, Self.hasValidCommandValue(type: type, length: length) {
                return MiotMessage(raw: pt, opcode: opcode, seq: seq, siid: siid, piid: piid,
                                   valueLength: length, typeId: type, valueBytes: Array(pt[11...]))
            }
            fallthrough

        case 0x03:
            guard pt.count >= 13 else { return nil }
            let length = Int(pt[11])
            let type = pt[12]
            guard pt.count == 13 + length, Self.hasValidResponseValue(type: type, length: length) else { return nil }
            return MiotMessage(raw: pt, opcode: opcode, seq: seq, siid: siid, piid: piid,
                               errorCode: opcode == 0x03 ? Int(pt[9]) << 8 | Int(pt[10]) : 0,
                               valueLength: length, typeId: type, valueBytes: Array(pt[13...]))

        default:
            return nil
        }
    }

    private static func hasValidCommandValue(type: UInt8, length: Int) -> Bool {
        switch type {
        case 0x01: return length == 1
        case 0x03: return length == 2
        case 0x05: return length == 4
        default: return false
        }
    }

    private static func hasValidResponseValue(type: UInt8, length: Int) -> Bool {
        switch type {
        case 0x00, 0xF0: return length == 0 || (type == 0x00 && length == 1)
        case 0x10: return length == 1
        case 0x30: return length == 2
        case 0x50: return length == 4
        default: return false
        }
    }
}

/// 端口数据（SIID=2, PIID 1..4 = C1/C2/C3/A），四字节布局：
///   [0]=状态 0x00 空闲 / 0x01 单口 / 0x11 C3+A 合并, [1]=code（PDO 档位/硬件状态码）,
///   [2]=电流 ×0.1A, [3]=电压 ×0.1V
public struct PortData: Sendable, Equatable {
    public var state: UInt8
    public var code: UInt8
    public var current: Double   // A
    public var voltage: Double   // V

    public init(state: UInt8, code: UInt8, current: Double, voltage: Double) {
        self.state = state
        self.code = code
        self.current = current
        self.voltage = voltage
    }

    /// 与 Windows 版对齐：C# 是 Math.Round(v*c, 1)，即「四舍六入五成双」。
    /// 用 half-away 的 rounded() 会在 20.1V×2.5A=50.25W 这种正好在中点的值上算出 50.3，
    /// 而 Windows 版显示 50.2，两端不一致。
    public var power: Double { (voltage * current * 10).rounded(.toNearestOrEven) / 10 }
    public var isIdle: Bool { state == 0x00 }

    public static func parse(_ valueBytes: [UInt8]?) -> PortData? {
        guard let b = valueBytes, b.count == 4 else { return nil }
        return PortData(state: b[0], code: b[1], current: Double(b[2]) / 10.0, voltage: Double(b[3]) / 10.0)
    }

    /// 端口序号 1..4 对应的名字：C1 / C2 / C3 / A。
    public static func portName(_ index: Int) -> String {
        index == 4 ? "A" : "C\(index)"
    }
}
