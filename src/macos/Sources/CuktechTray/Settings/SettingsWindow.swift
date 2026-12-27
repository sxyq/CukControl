#if os(macOS)
import AppKit
import Combine
import SwiftUI
import UserNotifications
import CuktechCore
import CuktechBle

/// 设置面板要发给蓝牙层的动作。界面只管「用户点了什么」，
/// 具体怎么读怎么写全部回到 DeviceSession（它握着命令通道）。
enum SettingsAction {
    case reload
    case screenTimeout(Int)
    case idleScreenOff(Bool)
    case screenLock(Bool)
    case usbALowCurrent(Bool)
    case language(Int)
    case protocolCap(port: Int, cap: ProtocolCap, on: Bool)
    case countdown(port: Int, minutes: Int)

    /// 日志里用的名字
    var name: String {
        switch self {
        case .reload: return "读取设置"
        case .screenTimeout: return "息屏时间"
        case .idleScreenOff: return "空闲息屏"
        case .screenLock: return "方向锁"
        case .usbALowCurrent: return "USB-A 小电流"
        case .language: return "语言"
        case .protocolCap(let p, let c, _): return "\(PortData.portName(p)) \(c.label)"
        case .countdown(let p, _): return "\(PortData.portName(p)) 定时断电"
        }
    }
}

final class SettingsModel: ObservableObject {
    @Published var deviceAddress: String?
    @Published var deviceLabel = "未选择设备"
    @Published var firmware: String?
    @Published var charging = ChargingPreferences()
    @Published var chargingError: String?
    @Published var settings = DeviceSettings()
    @Published var connected = false
    @Published var loading = false
    /// 设备命令串行执行；本机显示选项不受影响。
    @Published var busy = false
    @Published var error: String?

    var onAction: ((SettingsAction) -> Void)?
    var onChargingPreferences: ((String, ChargingPreferences) throws -> Void)?

    func preference<Value>(_ key: WritableKeyPath<ChargingPreferences, Value>) -> Binding<Value> {
        Binding(get: { self.charging[keyPath: key] }, set: { [deviceAddress] value in
            guard let deviceAddress, deviceAddress == self.deviceAddress,
                  let save = self.onChargingPreferences else { return }
            var updated = self.charging
            updated[keyPath: key] = value
            guard updated.lowWatts > 0, updated.lowSeconds > 0 else {
                self.chargingError = "功率和持续秒数须大于 0"
                return
            }
            do {
                try save(deviceAddress, updated)
                self.charging = updated
                self.chargingError = nil
            } catch {
                self.chargingError = "保存充电设置失败：\(error.localizedDescription)"
            }
        })
    }

    func notification(_ key: WritableKeyPath<ChargingPreferences, Bool>) -> Binding<Bool> {
        let option = preference(key)
        return Binding(get: { option.wrappedValue }, set: { [deviceAddress] enabled in
            guard enabled else { option.wrappedValue = false; return }
            Task { @MainActor in
                do {
                    let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert])
                    guard deviceAddress == self.deviceAddress else { return }
                    if granted { option.wrappedValue = true }
                    else { self.chargingError = "请在「系统设置 → 通知」中允许 CukControl 发送通知" }
                } catch {
                    if deviceAddress == self.deviceAddress {
                        self.chargingError = "请求通知权限失败：\(error.localizedDescription)"
                    }
                }
            }
        })
    }

    func reload() {
        guard !loading else { return }
        loading = true
        error = nil
        onAction?(.reload)
    }

    // 下面这几个都是「先改本地、再写设备」：面板立刻响应，
    // 真写失败了由 controller 回读一遍把界面拉回真实状态。

    func setScreenTimeout(_ v: Int) {
        settings.screenTimeout = v
        onAction?(.screenTimeout(v))
    }

    func setIdleScreenOff(_ on: Bool) {
        settings.idleScreenOff = on
        onAction?(.idleScreenOff(on))
    }

    func setScreenLock(_ on: Bool) {
        settings.screenLock = on
        onAction?(.screenLock(on))
    }

    func setUSBLowCurrent(_ on: Bool) {
        settings.usbALowCurrent = on
        onAction?(.usbALowCurrent(on))
    }

    func setLanguage(_ v: Int) {
        settings.language = v
        onAction?(.language(v))
    }

    /// 协议是位掩码，本地也要按位改，不然界面会跳回旧值。
    func setProtocol(port: Int, cap: ProtocolCap, on: Bool) {
        if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {
            let mask = UInt32(1) << bit
            settings.protocolFlags = on ? (flags | mask) : (flags & ~mask)
        }
        onAction?(.protocolCap(port: port, cap: cap, on: on))
    }

    func setCountdown(port: Int, minutes: Int) {
        if port >= 1 && port <= 4 { settings.countdowns[port - 1] = minutes }
        onAction?(.countdown(port: port, minutes: minutes))
    }
}

// MARK: - 界面

struct SettingsView: View {
    @ObservedObject var model: SettingsModel
    @ObservedObject var panel: PanelModel
    let schedule: ClockSchedule
    var onClose: () -> Void
    @ViewState private var showDeviceSettings = false

    private var s: DeviceSettings { model.settings }
    private var enabled: Bool { model.connected && !model.busy && !model.loading }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
            Divider()

            if model.deviceAddress != nil {
                Picker("设置范围", selection: $showDeviceSettings) {
                    Text("本机设置").tag(false)
                    Text("充电器设置").tag(true)
                }
                .pickerStyle(.segmented).labelsHidden()
                .padding(.horizontal, 20).padding(.top, 14)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if showDeviceSettings, model.deviceAddress != nil {
                        section("设备信息") {
                            LabeledContent("固件版本", value: model.firmware ?? "—")
                        }
                        screenSection
                        powerSection
                        timerSection
                        miscSection
                    } else {
                        displaySection
                        if let address = model.deviceAddress {
                            VStack(alignment: .leading, spacing: 20) {
                                chargingSection
                                notificationSection
                                section("本机定时关闭", subtitle: "无需联网。Mac 须保持唤醒且 CukControl 运行；错过两小时内补执行，设备断连最多等五分钟；指令失败不重试。已发送的关电指令无法撤回。") {
                                    ClockScheduleView(schedule: schedule, device: address)
                                }
                            }
                            .id(address)
                        }
                    }
                }
                .padding(20)
            }
            .id(showDeviceSettings)

            Divider()
            HStack {
                Text(showDeviceSettings && model.deviceAddress != nil ? "更改直接写入充电器" : "设置保存在这台 Mac 上，即时生效")
                    .font(Theme.small).foregroundStyle(.secondary)
                Spacer()
                Button("关闭", action: onClose)
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .frame(width: 480)
        .frame(minHeight: 400, idealHeight: 660, maxHeight: .infinity)
        .background(WindowBackdrop().ignoresSafeArea())
        .materialActiveAppearance(.active)
        .tint(.blue)
        .font(Theme.small)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 38, height: 38)
                .accessibilityLabel("\(BuildInfo.appName) 应用图标")
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 7) {
                    Circle().fill(model.connected ? Color.green : Color.secondary)
                        .frame(width: 7, height: 7)
                    Text(model.deviceLabel).lineLimit(2)
                        .font(Theme.medium.weight(.semibold))
                    Spacer()
                    reloadButton
                }
                statusLine
            }
        }
    }

    private var reloadButton: some View {
        Button { model.reload() } label: {
            Label("重新读取", systemImage: "arrow.clockwise")
        }
        .buttonStyle(.bordered).controlSize(.small)
        .disabled(!model.connected || model.loading || model.busy)
        .help("重新从设备读一遍设置")
        .accessibilityLabel("重新读取设备设置")
    }

    // MARK: - 分块

    /// - Parameter subtitle: 放在标题下面的一句总说明，省得每一行都重复一遍。
    private func section<C: View>(_ title: String, subtitle: String? = nil,
                                  @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(Theme.medium.weight(.semibold))
                    .foregroundStyle(.primary)
                if let subtitle {
                    Text(subtitle)
                        .font(Theme.small)
                        .foregroundStyle(.secondary)
                }
            }
            VStack(alignment: .leading, spacing: 14) {
                content()
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor).opacity(0.65),
                        in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var displaySection: some View {
        section("显示与读取", subtitle: "适用于所有设备") {
            HStack {
                Picker("设备展示", selection: Binding(
                    get: { panel.classicDeviceView }, set: { panel.setClassicDeviceView($0) }
                )) {
                    Text("三维").tag(false)
                    Text("经典平面").tag(true)
                }
                .pickerStyle(.segmented).labelsHidden()
                Spacer(minLength: 16)
                Picker("读取间隔", selection: Binding(
                    get: { panel.pollInterval }, set: { panel.setPollInterval($0) }
                )) {
                    ForEach([1.0, 2, 3, 5, 10], id: \.self) { Text("\(Int($0)) 秒").tag($0) }
                }.fixedSize()
            }
        }
    }

    private var chargingSection: some View {
        section("端口与记录", subtitle: "别名用于当前设备及其历史记录，线材标签随下一次采集保存") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(1...4, id: \.self) { port in
                    HStack {
                        Text(PortData.portName(port)).frame(width: 22, alignment: .leading)
                        VStack(spacing: 4) {
                            TextField("端口别名", text: model.preference(\.aliases[port - 1]))
                                .accessibilityLabel("\(PortData.portName(port)) 别名")
                            TextField("线材标签（可选）", text: cableLabel(port))
                                .accessibilityLabel("\(PortData.portName(port)) 线材标签")
                        }
                    }
                }
            }
            switchRow("自动生成充电摘要", hint: "带载时记录，连续 30 秒无输出或断连时保存。手动采集会接替自动记录。",
                      value: model.charging.automaticSummary, enabled: true) {
                model.preference(\.automaticSummary).wrappedValue = $0
            }
        }
    }

    private func cableLabel(_ port: Int) -> Binding<String> {
        let labels = model.preference(\.cableLabels)
        return Binding(get: { labels.wrappedValue?[port] ?? "" }, set: { value in
            var updated = labels.wrappedValue ?? [:]
            updated[port] = value.isEmpty ? nil : value
            labels.wrappedValue = updated.isEmpty ? nil : updated
        })
    }

    private var notificationSection: some View {
        section("条件通知", subtitle: "仅用于当前设备") {
            HStack(spacing: 6) {
                Toggle("整机功率低于", isOn: model.notification(\.notifyLowPower))
                TextField("功率", value: model.preference(\.lowWatts), format: .number)
                    .frame(width: 56).accessibilityLabel("功率阈值，瓦")
                Text("W，持续")
                TextField("持续时间", value: model.preference(\.lowSeconds), format: .number)
                    .frame(width: 60).accessibilityLabel("持续时间，秒")
                Text("秒")
            }
            Grid(alignment: .leading, horizontalSpacing: 32, verticalSpacing: 10) {
                GridRow {
                    Toggle("端口开始或停止输出", isOn: model.notification(\.notifyPortChanges))
                    Toggle("设备异常断连", isOn: model.notification(\.notifyDisconnect))
                }
                GridRow {
                    Toggle("定时关闭完成", isOn: model.notification(\.notifySchedule))
                    Toggle("采集完成", isOn: model.notification(\.notifyCapture))
                }
            }
        }
        .toggleStyle(.checkbox)
    }

    private var screenSection: some View {
        section("屏幕") {
            VStack(alignment: .leading, spacing: 5) {
                Text("息屏时间")
                    .font(Theme.medium)
                    .foregroundStyle(.primary)
                HStack(spacing: 5) {
                    ForEach(ScreenTimeout.allCases, id: \.rawValue) { item in
                        chip(item.label,
                             on: s.screenTimeout == item.rawValue,
                             enabled: enabled && s.screenTimeout != nil) {
                            model.setScreenTimeout(item.rawValue)
                        }
                    }
                    Spacer(minLength: 0)
                }
            }
            switchRow("空闲息屏", hint: "没插设备时自动灭屏",
                      value: s.idleScreenOff, enabled: enabled && s.idleScreenOff != nil) {
                model.setIdleScreenOff($0)
            }
            switchRow("屏幕方向锁", hint: "锁住当前朝向，转动机身不翻转",
                      value: s.screenLock, enabled: enabled && s.screenLock != nil) {
                model.setScreenLock($0)
            }
        }
    }

    private var powerSection: some View {
        section("供电") {
            switchRow("USB-A 小电流", hint: "给耳机、手表这类要小电流的设备供电",
                      value: s.usbALowCurrent, enabled: enabled && s.usbALowCurrent != nil) {
                model.setUSBLowCurrent($0)
            }
            Divider().opacity(0.12)
            // 每口支持哪些协议在协议开关里是固定的（C1/C2 有 PD/PPS，C3/A 只有 UFCS/SCP），
            // 所以这里按口画几颗芯片，不画「不支持」的空按钮。
            // 中间那列是「现在实际谈成的协议」，只读，用来解释右边这些开关到底在管什么。
            ForEach(1...4, id: \.self) { port in
                HStack(spacing: 5) {
                    Text(PortData.portName(port))
                        .font(Theme.medium.weight(.medium))
                        .foregroundColor(Theme.fg)
                        .frame(width: 28, alignment: .leading)
                    Text(s.negotiations[port - 1]?.text ?? "—")
                        .font(Theme.medium.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .frame(width: 76, alignment: .leading)
                    Spacer(minLength: 4)
                    ForEach(ProtocolCap.available(onPort: port), id: \.rawValue) { cap in
                        let on = s.protocolOn(cap, port: port)
                        chip(cap.label, on: on == true,
                             enabled: enabled && on != nil) {
                            model.setProtocol(port: port, cap: cap, on: !(on ?? false))
                        }
                    }
                }
            }
        }
    }

    private var timerSection: some View {
        section("充电器分钟倒计时", subtitle: "蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。") {
            ForEach(1...4, id: \.self) { port in
                HStack(spacing: 6) {
                    Text(PortData.portName(port))
                        .font(Theme.medium.weight(.medium))
                        .foregroundColor(Theme.fg)
                        .frame(width: 28, alignment: .leading)
                    Text(s.countdowns[port - 1].map { $0 > 0 ? "\($0) 分钟后断开" : "未启用" } ?? missingValue)
                        .font(Theme.medium.monospacedDigit())
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 4)
                    countdownButton(port: port, current: s.countdowns[port - 1])
                }
            }
        }
    }

    private var miscSection: some View {
        section("语言") {
            HStack(spacing: 6) {
                Text("屏幕语言")
                    .font(Theme.medium)
                    .foregroundColor(Theme.fg)
                Spacer(minLength: 4)
                chip("中文", on: s.language == 1, enabled: enabled && s.language != nil) {
                    model.setLanguage(1)
                }
                chip("English", on: s.language == 0, enabled: enabled && s.language != nil) {
                    model.setLanguage(0)
                }
            }
        }
    }

    // MARK: - 控件

    private func switchRow(_ title: String, hint: String,
                           value: Bool?, enabled: Bool,
                           set: @escaping (Bool) -> Void) -> some View {
        HStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(Theme.medium)
                    .foregroundStyle(.primary)
                Text(value == nil && model.connected && !model.loading ? "暂未读到此项" : hint)
                    .font(Theme.small)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Toggle("", isOn: Binding(get: { value ?? false }, set: { set($0) }))
                .labelsHidden()
                .toggleStyle(.switch)
                .accessibilityLabel(title)
                .disabled(!enabled)
        }
    }

    private func chip(_ title: String, on: Bool, enabled: Bool,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.small.weight(on ? .semibold : .regular))
                .foregroundColor(on ? .blue : Theme.fg)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 7)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(on ? Color.blue.opacity(0.12) : Theme.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(on ? Color.blue.opacity(0.5) : Theme.border, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    private func countdownButton(port: Int, current: Int?) -> some View {
        Button {
            popUpCountdown(port: port, current: current)
        } label: {
            HStack(spacing: 3) {
                Text(current.map(CountdownOption.label) ?? "—")
                    .font(Theme.small.weight((current ?? 0) > 0 ? .semibold : .regular))
                Image(systemName: "chevron.down")
                    .font(Theme.small.weight(.semibold))
            }
            .frame(width: 90)
            .foregroundColor((current ?? 0) > 0 ? Theme.fg : Theme.dim)
            .padding(.horizontal, 7)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill((current ?? 0) > 0 ? Theme.cardOn : Theme.card)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .help("设定后到点自动断开这一口（0 = 关闭）；未读到现值时仍可尝试写入")
        .accessibilityLabel("\(PortData.portName(port)) 定时断电，\(current.map(CountdownOption.label) ?? "暂无数据")")
    }

    /// 窗口还没成为 key window 时，SwiftUI 的 Menu 第一次点击打不开。
    private func popUpCountdown(port: Int, current: Int?) {
        let menu = NSMenu()
        menu.autoenablesItems = false
        // 面板本身是暗色，系统菜单默认跟外观走会白得刺眼（App 没被激活时更明显）
        let target = PickIntTarget { [model] v in model.setCountdown(port: port, minutes: v) }
        for v in CountdownOption.all {
            let mi = NSMenuItem(title: CountdownOption.label(v),
                                action: #selector(PickIntTarget.pick(_:)),
                                keyEquivalent: "")
            mi.target = target
            mi.representedObject = v
            mi.state = current.map { $0 == v } == true ? .on : .off
            menu.addItem(mi)
        }
        let p = NSEvent.mouseLocation
        menu.popUp(positioning: nil, at: NSPoint(x: p.x - 6, y: p.y - 6), in: nil)
    }

    private var missingValue: String {
        if !model.connected { return "—" }
        return model.loading ? "读取中…" : "暂未读到"
    }

    @ViewBuilder
    private var statusLine: some View {
        if let err = (!showDeviceSettings ? model.chargingError : nil) ?? model.error {
            Text(err)
                .font(Theme.small)
                .foregroundColor(Theme.bad)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        } else if !model.connected {
            Text("本机设置可用，连接后可修改充电器设置")
                .font(Theme.small)
                .foregroundColor(Theme.dim)
        } else if model.busy || model.loading {
            HStack(spacing: 5) {
                ProgressView().controlSize(.mini)
                Text(model.busy ? "正在写入设备并回读…" : "正在读取设备设置…")
                    .font(Theme.small).foregroundColor(Theme.dim)
            }
        } else if s.loadedCount == 0 {
            Text("暂未读到设备设置，可重新读取")
                .font(Theme.small)
                .foregroundColor(Theme.dim)
        } else {
            Text("已读取 \(s.loadedCount) 项设备设置")
                .font(Theme.small)
                .foregroundColor(Theme.dim)
        }
    }
}

/// NSMenuItem 的 target 必须是 Objective-C 对象，闭包里带回选中的整数。
final class PickIntTarget: NSObject {
    private let handler: (Int) -> Void
    init(_ handler: @escaping (Int) -> Void) { self.handler = handler }
    @objc func pick(_ sender: NSMenuItem) {
        if let v = sender.representedObject as? Int { handler(v) }
    }
}

// MARK: - 窗口

final class SettingsController: NSObject, NSWindowDelegate {
    static let shared = SettingsController()

    let model = SettingsModel()
    /// 会话会随「重新配对」重建，所以不是 let。
    private weak var session: DeviceSession?
    private var bindingID = UUID()
    private var window: NSWindow?
    private var hosting: NSHostingView<SettingsView>?
    private var reloadTask: Task<Void, Never>?
    var onLog: ((String) -> Void)?
    var onChargingPreferences: ((String, ChargingPreferences) throws -> Void)? {
        get { model.onChargingPreferences }
        set { model.onChargingPreferences = newValue }
    }

    override init() {
        super.init()
        model.onAction = { [weak self] action in self?.perform(action) }
    }

    func updateConnection(_ device: TrayDevice) {
        guard model.deviceAddress == device.profile.id else { return }
        let wasConnected = model.connected
        attach(device)
        if !wasConnected, model.connected, window?.isVisible == true { model.reload() }
    }

    func detachDevice(_ id: String) {
        if model.deviceAddress == id { attach(nil) }
    }

    private func attach(_ device: TrayDevice?) {
        let id = device?.profile.id
        let nextSession = device?.session
        let label = device?.profile.label ?? "未选择设备"
        let connected = device?.snapshot.connected ?? false
        if model.deviceAddress != id {
            model.charging = device?.profile.charging ?? ChargingPreferences()
            model.chargingError = nil
        }
        model.firmware = device?.snapshot.firmware
        if model.deviceAddress != id || session !== nextSession || (model.connected && !connected) {
            bindingID = UUID()
            session = nextSession
            model.deviceAddress = id
            model.settings = DeviceSettings()
            model.error = nil
            model.loading = false
            model.busy = false
        }
        if model.deviceLabel != label { model.deviceLabel = label }
        if model.connected != connected { model.connected = connected }
    }

    func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule) {
        attach(device)
        let firstTime = window == nil
        let win = window ?? makeWindow(panelModel: panelModel, schedule: schedule)
        window = win
        if firstTime { win.center() }
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        fitWindow()
        onLog?("[settings] 窗口 \(Int(win.frame.width))x\(Int(win.frame.height)) "
               + "内容 \(Int(hosting?.fittingSize.width ?? 0))x\(Int(hosting?.fittingSize.height ?? 0))")
        if model.connected { model.reload() }
    }

    private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -> NSWindow {
        let host = FirstMouseHostingView(rootView: SettingsView(model: model, panel: panelModel, schedule: schedule,
                                                               onClose: { [weak self] in
            self?.window?.performClose(nil)
        }))
        hosting = host

        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 660),
                           styleMask: [.titled, .closable, .resizable, .fullSizeContentView],
                           backing: .buffered,
                           defer: false)
        win.title = "\(BuildInfo.appName) · 设备设置"
        // 让已有模糊背景延伸至红绿灯下方，正文仍遵守标题栏安全区域。
        win.titlebarAppearsTransparent = true
        win.contentMinSize = NSSize(width: 480, height: 400)
        win.contentMaxSize = NSSize(width: 480, height: CGFloat.greatestFiniteMagnitude)
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.level = .floating
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self
        win.contentView = host
        return win
    }

    /// 保留完整窗口高度，避免全尺寸内容窗口反复扣除标题栏高度。
    private func fitWindow() {
        guard let win = window, let screen = win.screen ?? NSScreen.main else { return }
        let visible = screen.visibleFrame.insetBy(dx: 8, dy: 8)
        var frame = win.frame
        frame.size.width = 480
        frame.size.height = min(frame.height, visible.height)
        frame.origin.x = min(max(win.frame.minX, visible.minX), visible.maxX - frame.width)
        frame.origin.y = min(max(win.frame.maxY - frame.height, visible.minY), visible.maxY - frame.height)
        win.maxSize = NSSize(width: frame.width, height: visible.height)
        win.setFrame(frame, display: true)
    }

    // MARK: - 动作

    private func perform(_ action: SettingsAction) {
        guard let session else {
            model.loading = false
            model.busy = false
            model.error = "还没连上充电器"
            return
        }
        let binding = bindingID
        if case .reload = action {
            reloadTask?.cancel()
            reloadTask = Task { @MainActor in
                let s = await session.reloadSettings()
                guard self.bindingID == binding else { return }
                self.model.settings = s
                self.model.loading = false
                self.reloadTask = nil
            }
            return
        }

        model.busy = true
        model.error = nil
        Task { @MainActor in
            do {
                switch action {
                case .reload:
                    break
                case .screenTimeout(let v):
                    try await session.setScreenTimeout(v)
                case .idleScreenOff(let on):
                    try await session.setIdleScreenOff(on)
                case .screenLock(let on):
                    try await session.setScreenLock(on)
                case .usbALowCurrent(let on):
                    try await session.setUSBLowCurrent(on)
                case .language(let v):
                    try await session.setLanguage(v)
                case .protocolCap(let port, let cap, let on):
                    try await session.setProtocol(cap, port: port, on: on)
                case .countdown(let port, let minutes):
                    try await session.setCountdown(port: port, minutes: minutes)
                }
                self.onLog?("[settings] \(action.name) 写入成功")
            } catch {
                self.onLog?("[settings] \(action.name) 失败：\(error)")
                if self.bindingID == binding { self.model.error = "\(action.name)：\(error)" }
            }
            // 无论成功失败都回读一次：失败时别把界面留在「假成功」上，
            // 成功时也能看到固件顺手改掉的别的位（倒计时会被重置）。
            guard self.bindingID == binding else { return }
            let settings = await session.reloadSettings()
            guard self.bindingID == binding else { return }
            self.model.settings = settings
            self.model.busy = false
        }
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        reloadTask?.cancel()
        reloadTask = nil
        closing.delegate = nil
        closing.contentView = nil
        window = nil
        hosting = nil
        attach(nil)
    }
}
#endif
