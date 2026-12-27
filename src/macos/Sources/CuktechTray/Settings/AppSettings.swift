import Foundation
import CuktechCore

struct ChargingPreferences: Codable, Equatable, Sendable {
    var aliases = Array(repeating: "", count: 4)
    var cableLabels: [Int: String]?
    var automaticSummary = false
    var notifyLowPower = false
    var notifyPortChanges = false
    var notifyDisconnect = false
    var notifyCapture = false
    var notifySchedule = false
    var lowWatts = 5.0
    var lowSeconds = 60

    var anyNotification: Bool {
        notifyLowPower || notifyPortChanges || notifyDisconnect || notifyCapture || notifySchedule
    }
}

struct DeviceProfile: Codable, Identifiable, Sendable {
    var mac: String
    var tokenHex: String
    var name = ""
    var enabled = true
    var peripheralId: String?
    var charging: ChargingPreferences?

    var id: String { mac }
    var displayName: String { name.isEmpty ? "CUKTECH 10 Ultra" : name }
    var label: String { "\(displayName) · \(mac)" }
    var shortLabel: String { "\(displayName) · \(mac.suffix(5))" }
    var macBytes: [UInt8]? { Self.bytes(mac.replacingOccurrences(of: ":", with: ""), count: 6) }
    var tokenBytes: [UInt8]? { Self.bytes(tokenHex.trimmingCharacters(in: .whitespacesAndNewlines), count: 12) }

    func displayPortName(_ index: Int) -> String {
        let port = PortData.portName(index)
        let alias = charging?.aliases[index - 1].trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return alias.isEmpty ? port : "\(port) · \(alias)"
    }

    static func normalizedMac(_ raw: String) -> String? {
        let hex = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ":", with: "").replacingOccurrences(of: "-", with: "")
        return bytes(hex, count: 6)?.map { String(format: "%02X", $0) }.joined(separator: ":")
    }

    private static func bytes(_ hex: String, count: Int) -> [UInt8]? {
        let chars = Array(hex.utf8)
        guard chars.count == count * 2,
              chars.allSatisfy({ (48...57).contains($0) || (65...70).contains($0) || (97...102).contains($0) })
        else { return nil }
        let pairs = stride(from: 0, to: chars.count, by: 2).compactMap {
            UInt8(String(decoding: chars[$0...($0 + 1)], as: UTF8.self), radix: 16)
        }
        return pairs.count == count ? pairs : nil
    }
}

/// 配置放在 ~/Library/Application Support/CuktechTray/config.json。
public struct AppSettings: Codable, Sendable {
    public var mac: String = ""
    public var tokenHex: String = ""
    public var pollInterval: Double = 2.0
    public var showWattsInMenuBar: Bool = true
    /// 首次启动的隐私说明有没有点过「同意并继续」。老配置里没有这个字段，按 false 算（继续问一次）。
    public var privacyAccepted: Bool = false
    /// 上次连上的那台设备（CBPeripheral.identifier 的字符串）。
    /// 有了它，重连 / 系统唤醒后可以直接从「系统已连接的设备」里认出它，不用等广播。
    /// **必须是 String? 而不是 String = ""**：非可选会让老配置（没这个键）整个解码失败，
    /// 而解码失败会退回默认值、下一次存盘就把 mac / token 冲掉，用户得重新配对。
    public var peripheralId: String?
    /// 面板窗口是否「始终在最前」（跨 App 置顶，不只在本 App 内固定）。
    /// 老配置没有这个键，按 false 算；解不出来也不该影响其它字段。
    public var alwaysOnTop: Bool = false
    /// 菜单栏是否使用固定宽度。
    /// 默认开：读数每秒在变，宽度跟着变会把右边其它菜单栏图标推来推去。
    /// 老配置没有这个键，按 true 算（这才是「修好抖动」的默认行为）。
    public var fixedMenuBarWidth: Bool = true
    /// 面板背景是否用毛玻璃质感（`NSVisualEffectView`，13 以上都走这条路）。
    /// 老配置没有这个键，按 **false** 算 —— 0.1.6 默认开，结果 26/27 上把面板冲成中灰、次要文字看不清
    /// （issue #6），0.1.7 起改成默认关、要的话在托盘菜单里自己勾。
    public var glassPanel: Bool = false
    /// 启动后延迟检查一次 CukControl 更新；关闭时只响应菜单里的手动操作。
    public var checkUpdatesOnStart: Bool = true
    /// 曲线页看多久（秒）：60 / 300 / 900 / 1800。点曲线页右上角胶囊循环切换。
    /// 老配置没有这个键时默认显示最近 60 秒。
    public var chartSeconds: Int = 60
    public var classicDeviceView: Bool = false
    public var captureReportOrder: [String] = []
    var devices: [DeviceProfile] = []
    var selectedDevice: String?
    var clockRules: [ClockRule] = []

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case mac, tokenHex, pollInterval, showWattsInMenuBar, privacyAccepted
        case peripheralId, alwaysOnTop
        case fixedMenuBarWidth, glassPanel, checkUpdatesOnStart
        case chartSeconds, classicDeviceView, captureReportOrder
        case devices, selectedDevice, clockRules
    }

    /// 手写解码：缺字段一律回落到默认值，别让新增字段把老用户的 config.json 判成坏文件。
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        mac = try c.decodeIfPresent(String.self, forKey: .mac) ?? ""
        tokenHex = try c.decodeIfPresent(String.self, forKey: .tokenHex) ?? ""
        let poll = try c.decodeIfPresent(Double.self, forKey: .pollInterval) ?? 2.0
        pollInterval = (0.5...10).contains(poll) ? poll : 2.0
        showWattsInMenuBar = try c.decodeIfPresent(Bool.self, forKey: .showWattsInMenuBar) ?? true
        privacyAccepted = try c.decodeIfPresent(Bool.self, forKey: .privacyAccepted) ?? false
        // 可选：老配置没有这个键就是 nil（千万别写成 ?? ""，语义上是「还不知道」而不是「空」）
        peripheralId = try c.decodeIfPresent(String.self, forKey: .peripheralId)
        alwaysOnTop = try c.decodeIfPresent(Bool.self, forKey: .alwaysOnTop) ?? false
        fixedMenuBarWidth = try c.decodeIfPresent(Bool.self, forKey: .fixedMenuBarWidth) ?? true
        glassPanel = try c.decodeIfPresent(Bool.self, forKey: .glassPanel) ?? false
        checkUpdatesOnStart = try c.decodeIfPresent(Bool.self, forKey: .checkUpdatesOnStart) ?? true
        let chart = try c.decodeIfPresent(Int.self, forKey: .chartSeconds) ?? 60
        chartSeconds = (chart >= 10 && chart <= 1800) ? chart : 60
        classicDeviceView = try c.decodeIfPresent(Bool.self, forKey: .classicDeviceView) ?? false
        captureReportOrder = try c.decodeIfPresent([String].self, forKey: .captureReportOrder) ?? []
        if let devices = try c.decodeIfPresent([DeviceProfile].self, forKey: .devices), !devices.isEmpty {
            self.devices = devices
        } else if let address = DeviceProfile.normalizedMac(mac) {
            var legacy = DeviceProfile(mac: address, tokenHex: tokenHex)
            legacy.peripheralId = peripheralId
            if legacy.tokenBytes != nil { devices = [legacy] }
        }
        selectedDevice = try c.decodeIfPresent(String.self, forKey: .selectedDevice)
        clockRules = (try c.decodeIfPresent([ClockRule].self, forKey: .clockRules) ?? [])
            .filter { rule in devices.contains(where: { $0.id == rule.device }) &&
                (rule.port.map { (1...4).contains($0) } ?? true) }
    }

    public static var directory: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/CuktechTray", isDirectory: true)
    }

    public static var fileURL: URL { directory.appendingPathComponent("config.json") }
    public static var logURL: URL { directory.appendingPathComponent("tray.log") }

    public static func load() throws -> AppSettings {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return AppSettings() }
        return try JSONDecoder().decode(AppSettings.self, from: Data(contentsOf: fileURL))
    }

    public func save() throws {
        let files = FileManager.default
        try files.createDirectory(at: AppSettings.directory, withIntermediateDirectories: true,
                                  attributes: [.posixPermissions: 0o700])
        try files.setAttributes([.posixPermissions: 0o700], ofItemAtPath: AppSettings.directory.path)
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted, .sortedKeys]
        var saved = self
        if let first = devices.first {
            saved.mac = first.mac
            saved.tokenHex = first.tokenHex
            saved.peripheralId = first.peripheralId
        }
        try enc.encode(saved).write(to: AppSettings.fileURL, options: .atomic)
        try files.setAttributes([.posixPermissions: 0o600], ofItemAtPath: AppSettings.fileURL.path)
    }
}

