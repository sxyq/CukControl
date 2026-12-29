import Foundation
import CuktechCore

enum CableMaterialKind: String, Sendable {
    case nylonBraided
    case softSilicone
    case kevlarBraided
    case liquidSilicone
    case matteTPE
    case alloyBraided
}

struct CableStyleOption: Identifiable, Equatable, Sendable {
    let id: String
    let code: String
    let material: String
    let materialKind: CableMaterialKind
    let textureTag: String
    let spec: String
    let iconName: String
    let tintRGB: (Double, Double, Double)

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.id == rhs.id }
}

enum CablePresets {
    static let usbC: [CableStyleOption] = [
        CableStyleOption(id: "样式一 · 编织线 240W", code: "样式一", material: "尼龙编织",
                         materialKind: .nylonBraided, textureTag: "高密斜纹", spec: "240W",
                         iconName: "waveform.path.ecg", tintRGB: (0.23, 0.48, 0.85)),
        CableStyleOption(id: "样式二 · 硅胶线 140W", code: "样式二", material: "亲肤硅胶",
                         materialKind: .softSilicone, textureTag: "雾面亲肤", spec: "140W",
                         iconName: "capsule.fill", tintRGB: (0.12, 0.59, 0.53)),
        CableStyleOption(id: "样式三 · 凯夫拉 100W", code: "样式三", material: "凯夫拉编织",
                         materialKind: .kevlarBraided, textureTag: "芳纶防弹", spec: "100W",
                         iconName: "shield.lefthalf.filled", tintRGB: (0.78, 0.48, 0.18)),
        CableStyleOption(id: "样式四 · 液态硅胶 100W", code: "样式四", material: "液态硅胶",
                         materialKind: .liquidSilicone, textureTag: "高光柔滑", spec: "100W",
                         iconName: "drop.fill", tintRGB: (0.57, 0.43, 0.76)),
        CableStyleOption(id: "样式五 · TPE 线 60W", code: "样式五", material: "原装 TPE",
                         materialKind: .matteTPE, textureTag: "原厂磨砂", spec: "60W",
                         iconName: "cable.connector", tintRGB: (0.45, 0.52, 0.62)),
    ]

    static let usbA: [CableStyleOption] = [
        CableStyleOption(id: "样式一 · 编织线 66W", code: "样式一", material: "尼龙编织",
                         materialKind: .nylonBraided, textureTag: "高密斜纹", spec: "66W",
                         iconName: "waveform.path.ecg", tintRGB: (0.23, 0.48, 0.85)),
        CableStyleOption(id: "样式二 · 硅胶线 60W", code: "样式二", material: "亲肤硅胶",
                         materialKind: .softSilicone, textureTag: "雾面亲肤", spec: "60W",
                         iconName: "capsule.fill", tintRGB: (0.12, 0.59, 0.53)),
        CableStyleOption(id: "样式三 · 铝合金 60W", code: "样式三", material: "铝合金编织",
                         materialKind: .alloyBraided, textureTag: "金属拉丝", spec: "60W",
                         iconName: "shield.lefthalf.filled", tintRGB: (0.78, 0.48, 0.18)),
        CableStyleOption(id: "样式四 · TPE 线 30W", code: "样式四", material: "原装 TPE",
                         materialKind: .matteTPE, textureTag: "原厂磨砂", spec: "30W",
                         iconName: "cable.connector", tintRGB: (0.57, 0.43, 0.76)),
    ]

    static func options(for port: Int) -> [CableStyleOption] {
        port == 4 ? usbA : usbC
    }

    static func labels(for port: Int) -> [String] {
        options(for: port).map(\.id)
    }

    static func option(matching label: String?, port: Int) -> CableStyleOption? {
        guard let trimmed = label?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return options(for: port).first { $0.id == trimmed || $0.code == trimmed }
    }

    static func randomFourPortLabels() -> [Int: String] {
        var usedMaterials: Set<String> = []
        var result: [Int: String] = [:]
        var port = 1
        for item in usbC.shuffled() {
            guard port <= 3 else { break }
            if usedMaterials.insert(item.material).inserted {
                result[port] = item.id
                port += 1
            }
        }
        let chosenA = usbA.shuffled().first { !usedMaterials.contains($0.material) } ?? usbA.shuffled().first
        if let chosenA {
            result[4] = chosenA.id
        }
        return result
    }
}

enum RestartResumePolicy: String, CaseIterable, Codable, Sendable {
    case ask
    case autoResume
    case alwaysNew

    var label: String {
        switch self {
        case .ask: return "每次询问"
        case .autoResume: return "30分内续接"
        case .alwaysNew: return "总是新开"
        }
    }
}

struct ChargingPreferences: Codable, Equatable, Sendable {
    var aliases = Array(repeating: "", count: 4)
    var cableLabels: [Int: String]?
    var autoRecordingEnabled = true
    var autoSplitIdleMinutes = 5
    var restartResumePolicy: RestartResumePolicy = .ask
    var notifyLowPower = false
    var notifyPortChanges = false
    var notifyPortStop = false
    var notifyDisconnect = false
    var notifyCapture = false
    var notifySchedule = false
    var lowWatts = 5.0
    var lowSeconds = 60

    var anyNotification: Bool {
        notifyLowPower || notifyPortChanges || notifyPortStop || notifyDisconnect || notifyCapture || notifySchedule
    }

    init() {}

    private enum CodingKeys: String, CodingKey {
        case aliases, cableLabels
        case autoRecordingEnabled, autoSplitIdleMinutes, restartResumePolicy
        case notifyLowPower, notifyPortChanges, notifyPortStop
        case notifyDisconnect, notifyCapture, notifySchedule
        case lowWatts, lowSeconds
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let decodedAliases = try c.decodeIfPresent([String].self, forKey: .aliases) ?? []
        aliases = decodedAliases.count == 4 ? decodedAliases : Array(repeating: "", count: 4)
        cableLabels = try c.decodeIfPresent([Int: String].self, forKey: .cableLabels)
        autoRecordingEnabled = try c.decodeIfPresent(Bool.self, forKey: .autoRecordingEnabled) ?? true
        let splitMin = try c.decodeIfPresent(Int.self, forKey: .autoSplitIdleMinutes) ?? 5
        autoSplitIdleMinutes = [3, 5, 10, 15].contains(splitMin) ? splitMin : 5
        restartResumePolicy = try c.decodeIfPresent(RestartResumePolicy.self, forKey: .restartResumePolicy) ?? .ask
        notifyLowPower = try c.decodeIfPresent(Bool.self, forKey: .notifyLowPower) ?? false
        notifyPortChanges = try c.decodeIfPresent(Bool.self, forKey: .notifyPortChanges) ?? false
        notifyPortStop = try c.decodeIfPresent(Bool.self, forKey: .notifyPortStop) ?? notifyPortChanges
        notifyDisconnect = try c.decodeIfPresent(Bool.self, forKey: .notifyDisconnect) ?? false
        notifyCapture = try c.decodeIfPresent(Bool.self, forKey: .notifyCapture) ?? false
        notifySchedule = try c.decodeIfPresent(Bool.self, forKey: .notifySchedule) ?? false
        lowWatts = try c.decodeIfPresent(Double.self, forKey: .lowWatts) ?? 5.0
        lowSeconds = try c.decodeIfPresent(Int.self, forKey: .lowSeconds) ?? 60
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

/// 历史归档自动清理保留时长。
public enum HistoryRetentionDays: Int, Codable, CaseIterable, Equatable, Sendable, Identifiable {
    case unlimited = 0
    case oneDay = 1
    case sevenDays = 7
    case thirtyDays = 30

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .unlimited: return "不清理"
        case .oneDay: return "1 天"
        case .sevenDays: return "7 天"
        case .thirtyDays: return "30 天"
        }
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
    /// 新手引导是否已完成或跳过。老配置没有该键时按 false 算（仅自动展示一次）。
    public var onboardingCompleted: Bool = false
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
    /// 发现 GitHub 新版本时是否在应用内弹出更新提醒窗口。
    public var notifyUpdates: Bool = true
    /// 历史已归档记录自动清理保留天数：0 不清理，1 / 7 / 30 天。
    public var historyRetentionDays: Int = 0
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
        case mac, tokenHex, pollInterval, showWattsInMenuBar, privacyAccepted, onboardingCompleted
        case peripheralId, alwaysOnTop
        case fixedMenuBarWidth, glassPanel, checkUpdatesOnStart, notifyUpdates, historyRetentionDays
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
        onboardingCompleted = try c.decodeIfPresent(Bool.self, forKey: .onboardingCompleted) ?? false
        // 可选：老配置没有这个键就是 nil（千万别写成 ?? ""，语义上是「还不知道」而不是「空」）
        peripheralId = try c.decodeIfPresent(String.self, forKey: .peripheralId)
        alwaysOnTop = try c.decodeIfPresent(Bool.self, forKey: .alwaysOnTop) ?? false
        fixedMenuBarWidth = try c.decodeIfPresent(Bool.self, forKey: .fixedMenuBarWidth) ?? true
        glassPanel = try c.decodeIfPresent(Bool.self, forKey: .glassPanel) ?? false
        checkUpdatesOnStart = try c.decodeIfPresent(Bool.self, forKey: .checkUpdatesOnStart) ?? true
        notifyUpdates = try c.decodeIfPresent(Bool.self, forKey: .notifyUpdates) ?? true
        let retention = try c.decodeIfPresent(Int.self, forKey: .historyRetentionDays) ?? 0
        historyRetentionDays = [0, 1, 7, 30].contains(retention) ? retention : 0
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

