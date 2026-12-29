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

enum SettingsTab: String, CaseIterable, Hashable, Identifiable {
    case general = "通用与显示"
    case ports = "端口与记录"
    case hardware = "充电器硬件"
    case automation = "定时与通知"
    case about = "关于与更新"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .general: return "slider.horizontal.3"
        case .ports: return "cable.connector"
        case .hardware: return "bolt.shield.fill"
        case .automation: return "bell.badge.fill"
        case .about: return "info.circle.fill"
        }
    }

    var iconColor: Color {
        switch self {
        case .general: return .blue
        case .ports: return .teal
        case .hardware: return .orange
        case .automation: return .pink
        case .about: return .indigo
        }
    }

    var subtitle: String {
        switch self {
        case .general: return "监测风格、采样频率与菜单栏状态显示"
        case .ports: return "各口线材样式选择与自动分段记录"
        case .hardware: return "设备屏幕、小电流供电与快充协议开关"
        case .automation: return "系统通知提醒、硬件倒计时与本机定时"
        case .about: return "版本信息与 GitHub Release 更新同步"
        }
    }
}

final class SettingsModel: ObservableObject {
    @Published var selectedTab: SettingsTab = .general
    @Published var deviceAddress: String?
    @Published var deviceName = "未选择设备"
    @Published var firmware: String?
    @Published var charging = ChargingPreferences()
    @Published var chargingError: String?
    @Published var notificationError: String?
    @Published var notificationAuthStatus: UNAuthorizationStatus = .notDetermined
    @Published var testNotificationFeedback: String?
    @Published var checkUpdatesOnStart = true
    @Published var notifyUpdates = true
    @Published var historyRetentionDays: HistoryRetentionDays = .unlimited
    @Published var historyCleanupFeedback: String?
    @Published var presentingUpdateNotice = false
    @Published var showWattsInMenuBar = true
    @Published var fixedMenuBarWidth = true
    private static let notificationDenied = "请在「系统设置 → 通知」中允许 CukControl 发送通知"
    private var notificationFailure: (address: String, message: String)?
    private var notificationDeniedAddress: String?
    private var testFeedbackClearTask: Task<Void, Never>?
    private var historyFeedbackClearTask: Task<Void, Never>?
    @Published var settings = DeviceSettings()
    @Published var connected = false
    @Published var loading = false
    /// 设备命令串行执行；本机显示选项不受影响。
    @Published var busy = false
    @Published var error: String?

    var onAction: ((SettingsAction) -> Void)?
    var onChargingPreferences: ((String, ChargingPreferences) throws -> Void)?
    var onCheckUpdatesOnStartChanged: ((Bool) throws -> Void)?
    var onNotifyUpdatesChanged: ((Bool) throws -> Void)?
    var onHistoryRetentionChanged: ((HistoryRetentionDays, @escaping (Result<Int, Error>) -> Void) throws -> Void)?
    var onShowWattsInMenuBarChanged: ((Bool) throws -> Void)?
    var onFixedMenuBarWidthChanged: ((Bool) throws -> Void)?
    var onSendTestNotification: (() -> Void)?
    var onShowOnboarding: (() -> Void)?

    func setShowWattsInMenuBar(_ enabled: Bool) {
        do {
            try onShowWattsInMenuBarChanged?(enabled)
            showWattsInMenuBar = enabled
            chargingError = nil
        } catch {
            chargingError = "保存状态栏设置失败：\(error.localizedDescription)"
        }
    }

    func setFixedMenuBarWidth(_ enabled: Bool) {
        do {
            try onFixedMenuBarWidthChanged?(enabled)
            fixedMenuBarWidth = enabled
            chargingError = nil
        } catch {
            chargingError = "保存状态栏宽度设置失败：\(error.localizedDescription)"
        }
    }

    func setCheckUpdatesOnStart(_ enabled: Bool) {
        do {
            try onCheckUpdatesOnStartChanged?(enabled)
            checkUpdatesOnStart = enabled
            chargingError = nil
        } catch {
            chargingError = "保存更新设置失败：\(error.localizedDescription)"
        }
    }

    func setNotifyUpdates(_ enabled: Bool) {
        do {
            try onNotifyUpdatesChanged?(enabled)
            notifyUpdates = enabled
            chargingError = nil
        } catch {
            chargingError = "保存更新设置失败：\(error.localizedDescription)"
        }
    }

    func setHistoryRetentionDays(_ policy: HistoryRetentionDays) {
        do {
            try onHistoryRetentionChanged?(policy) { [weak self] result in
                DispatchQueue.main.async {
                    guard let self else { return }
                    self.historyFeedbackClearTask?.cancel()
                    switch result {
                    case .success(let deleted):
                        if policy == .unlimited {
                            self.historyCleanupFeedback = "已关闭自动清理"
                        } else if deleted > 0 {
                            self.historyCleanupFeedback = "已清理 \(deleted) 条过期记录"
                        } else {
                            self.historyCleanupFeedback = "保留最近 \(policy.label) 归档记录"
                        }
                        self.historyFeedbackClearTask = Task { @MainActor [weak self] in
                            try? await Task.sleep(for: .seconds(4))
                            guard !Task.isCancelled else { return }
                            self?.historyCleanupFeedback = nil
                        }
                    case .failure(let error):
                        self.chargingError = "清理历史记录失败：\(error.localizedDescription)"
                    }
                }
            }
            historyRetentionDays = policy
            chargingError = nil
        } catch {
            chargingError = "保存清理策略失败：\(error.localizedDescription)"
        }
    }

    func randomizeCableLabels() {
        guard let deviceAddress, let save = onChargingPreferences else { return }
        var updated = charging
        updated.cableLabels = CablePresets.randomFourPortLabels()
        do {
            try save(deviceAddress, updated)
            charging = updated
            chargingError = nil
        } catch {
            chargingError = "保存线材预设失败：\(error.localizedDescription)"
        }
    }

    func clearCableLabels() {
        guard let deviceAddress, let save = onChargingPreferences else { return }
        var updated = charging
        updated.cableLabels = nil
        do {
            try save(deviceAddress, updated)
            charging = updated
            chargingError = nil
        } catch {
            chargingError = "清空线材标签失败：\(error.localizedDescription)"
        }
    }

    func setAllDeviceNotifications(_ enabled: Bool) {
        guard let deviceAddress, let save = onChargingPreferences else { return }
        let apply: (Bool) -> Void = { [weak self] value in
            guard let self, self.deviceAddress == deviceAddress else { return }
            var updated = self.charging
            updated.notifyLowPower = value
            updated.notifyPortChanges = value
            updated.notifyPortStop = value
            updated.notifyDisconnect = value
            updated.notifyCapture = value
            updated.notifySchedule = value
            do {
                try save(deviceAddress, updated)
                self.charging = updated
                self.chargingError = nil
                if !value {
                    self.clearNotificationIssue(for: deviceAddress)
                }
            } catch {
                self.chargingError = "保存通知设置失败：\(error.localizedDescription)"
            }
        }
        if !enabled {
            apply(false)
            return
        }
        Task { @MainActor in
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
                guard self.notificationTargetIsAvailable(deviceAddress) else { return }
                let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
                guard self.notificationTargetIsAvailable(deviceAddress) else { return }
                self.notificationAuthStatus = status
                self.notificationDeniedAddress = granted ? nil : deviceAddress
                self.updateNotificationError()
                if granted { apply(true) }
            } catch {
                guard self.notificationTargetIsAvailable(deviceAddress) else { return }
                self.notificationFailure = (deviceAddress, "请求通知权限失败：\(error.localizedDescription)")
                self.updateNotificationError()
            }
        }
    }

    func markTestNotificationSent() {
        testFeedbackClearTask?.cancel()
        testNotificationFeedback = "已发送测试通知"
        testFeedbackClearTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            self?.testNotificationFeedback = nil
        }
    }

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
            guard enabled else {
                option.wrappedValue = false
                if let deviceAddress, self.deviceAddress == deviceAddress, !self.charging.anyNotification {
                    self.clearNotificationIssue(for: deviceAddress)
                }
                return
            }
            guard let deviceAddress else { return }
            Task { @MainActor in
                do {
                    let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
                    guard self.notificationTargetIsAvailable(deviceAddress) else { return }
                    let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
                    guard self.notificationTargetIsAvailable(deviceAddress) else { return }
                    self.notificationAuthStatus = status
                    self.notificationDeniedAddress = granted ? nil : deviceAddress
                    self.updateNotificationError()
                    if granted, self.deviceAddress == deviceAddress { option.wrappedValue = true }
                } catch {
                    guard self.notificationTargetIsAvailable(deviceAddress) else { return }
                    self.notificationFailure = (deviceAddress, "请求通知权限失败：\(error.localizedDescription)")
                    self.updateNotificationError()
                }
            }
        })
    }

    func notificationFailed(_ error: Error, for address: String) {
        let targetKey = deviceAddress ?? "app"
        guard targetKey == address || deviceAddress == nil else { return }
        if (error as? UNError)?.code == .notificationsNotAllowed {
            notificationDeniedAddress = targetKey
            notificationAuthStatus = .denied
        } else {
            notificationFailure = (targetKey, "通知提交失败：\(error.localizedDescription)")
        }
        updateNotificationError()
    }

    @MainActor func refreshNotificationPermission(for address: String) async {
        let targetKey = deviceAddress ?? "app"
        guard targetKey == address else { return }
        let authorization = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        guard !Task.isCancelled, (deviceAddress ?? "app") == address else { return }
        notificationAuthStatus = authorization
        let wantsNotifications = charging.anyNotification
        if authorization == .denied, wantsNotifications {
            notificationDeniedAddress = targetKey
        } else if authorization != .denied {
            notificationDeniedAddress = nil
        }
        updateNotificationError()
    }

    private func notificationTargetIsAvailable(_ address: String) -> Bool {
        deviceAddress == nil || deviceAddress == address
    }

    private func clearNotificationIssue(for address: String) {
        if notificationFailure?.address == address { notificationFailure = nil }
        if notificationDeniedAddress == address { notificationDeniedAddress = nil }
        updateNotificationError()
    }

    private func updateNotificationError() {
        let key = deviceAddress ?? "app"
        notificationError = notificationDeniedAddress == key ? Self.notificationDenied :
            (notificationFailure?.address == key ? notificationFailure?.message : nil)
    }

    func switchNotificationDevice(to address: String?) {
        if let address {
            if notificationFailure?.address != address { notificationFailure = nil }
            if notificationDeniedAddress != address { notificationDeniedAddress = nil }
        }
        updateNotificationError()
    }

    func reload() {
        guard !loading else { return }
        loading = true
        error = nil
        onAction?(.reload)
    }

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
    @ObservedObject private var updateCenter = UpdateCenter.shared
    let schedule: ClockSchedule
    var onClose: () -> Void
    @Namespace private var navNamespace
    @ViewState private var hoveredTab: SettingsTab?
    @ViewState private var windowRevealed = false
    @ViewState private var openCablePopoverPort: Int?
    @ViewState private var openCountdownPopoverPort: Int?
    @Environment(\.appearsActive) private var appearsActive
    private var s: DeviceSettings { model.settings }
    private var enabled: Bool { model.connected && !model.busy && !model.loading }
    private var availableTabs: [SettingsTab] {
        model.deviceAddress == nil ? [.general, .automation, .about] : SettingsTab.allCases
    }
    private var activeTab: SettingsTab {
        availableTabs.contains(model.selectedTab) ? model.selectedTab : .general
    }

    var body: some View {
        let tabAnim = AppleMotion.surface
        HStack(spacing: 0) {
            sidebar
                .frame(width: 204)
                .background(WindowBackdrop(material: .sidebar, blendingMode: .behindWindow,
                                           clearsWindowBackground: true).ignoresSafeArea(edges: .top))

            Divider()

            VStack(alignment: .leading, spacing: 0) {
                detailHeader
                Divider().opacity(0.6)
                let activeError: String? = switch activeTab {
                case .hardware: model.error
                case .automation: model.chargingError ?? model.error ?? model.notificationError
                default: model.chargingError ?? model.error
                }
                if let error = activeError {
                    Label(error, systemImage: "exclamationmark.triangle.fill")
                        .font(Theme.small)
                        .foregroundStyle(Theme.bad)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.bad.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.bad.opacity(0.22), lineWidth: 1))
                        .padding(.horizontal, 26)
                        .padding(.top, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        switch activeTab {
                        case .general:
                            generalPage
                        case .ports:
                            portsPage
                        case .hardware:
                            hardwarePage
                        case .automation:
                            automationPage
                        case .about:
                            aboutPage
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.top, 16)
                    .padding(.bottom, 26)
                    .id(activeTab)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 10)).combined(with: .scale(scale: 0.99, anchor: .top)),
                        removal: .opacity
                    ))
                }
                .animation(tabAnim, value: activeTab)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(WindowBackdrop(material: .underWindowBackground, blendingMode: .behindWindow,
                                       clearsWindowBackground: true).ignoresSafeArea(edges: .top))
        }
        .frame(minWidth: 680, idealWidth: 760, maxWidth: .infinity,
               minHeight: 520, idealHeight: 620, maxHeight: .infinity)
        .background {
            if !model.presentingUpdateNotice {
                Button("") { onClose() }
                    .keyboardShortcut(.cancelAction)
                    .opacity(0)
                    .frame(width: 0, height: 0)
            }
        }
        .overlay {
            if model.presentingUpdateNotice {
                UpdateNoticeModalOverlay(center: .shared) {
                    model.presentingUpdateNotice = false
                }
            }
        }
        .materialActiveAppearance(.active)
        .tint(.blue)
        .font(Theme.small)
        .opacity(windowRevealed ? 1 : 0)
        .offset(y: windowRevealed ? 0 : 6)
        .onAppear {
            withAnimation(AppleMotion.surface) {
                windowRevealed = true
            }
        }
    }

    // MARK: - 左侧导航栏

    private var sidebar: some View {
        let navAnim = AppleMotion.control
        return VStack(alignment: .leading, spacing: 14) {
            // 留出全尺寸窗口左上角交通灯空间
            HStack(spacing: 10) {
                ChargerThumbnailView(width: 28, height: 38)
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.deviceName)
                        .font(Theme.small.weight(.semibold))
                        .lineLimit(1)
                        .truncationMode(.middle)
                    HStack(spacing: 5) {
                        Circle()
                            .fill(model.connected ? Theme.ok : Color.secondary)
                            .frame(width: 6, height: 6)
                        Text(model.connected ? "蓝牙已连接" : "未连接")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.border, lineWidth: 1))
            .padding(.top, 36)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(availableTabs) { tab in
                    let selected = activeTab == tab
                    let hovered = hoveredTab == tab
                    Button {
                        withAnimation(navAnim) {
                            model.selectedTab = tab
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: tab.iconName)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(tab.iconColor.gradient, in: RoundedRectangle(cornerRadius: 6))
                            Text(tab.rawValue)
                                .font(Theme.small.weight(selected ? .semibold : .regular))
                                .foregroundStyle(selected ? .primary : .secondary)
                            Spacer(minLength: 4)
                            if tab == .about, updateCenter.availableRelease != nil {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background {
                            if selected {
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(Color.primary.opacity(0.08))
                                    .matchedGeometryEffect(id: "settingsSidebarPill", in: navNamespace)
                            } else if hovered {
                                RoundedRectangle(cornerRadius: 9)
                                    .fill(Color.primary.opacity(0.04))
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .onHover { inside in
                        withAnimation(AppleMotion.hover) {
                            hoveredTab = inside ? tab : (hoveredTab == tab ? nil : hoveredTab)
                        }
                    }
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }

            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: 2) {
                Text("CukControl v\(BuildInfo.version)")
                    .font(.system(size: 11, weight: .medium).monospacedDigit())
                    .foregroundStyle(.secondary)
                if let fw = model.firmware, !fw.isEmpty {
                    Text("固件 \(fw)")
                        .font(.system(size: 10).monospacedDigit())
                        .foregroundStyle(.secondary.opacity(0.8))
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
        .frame(maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: - 右侧顶部标题栏

    private var detailHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(activeTab.rawValue)
                    .font(Theme.large.weight(.semibold))
                Text(activeTab.subtitle)
                    .font(Theme.small)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            switch activeTab {
            case .hardware:
                if model.deviceAddress != nil {
                    ConnectionBadge(connected: model.connected).fixedSize()
                    reloadButton
                }
            case .about:
                Button {
                    updateCenter.check(automatically: false)
                } label: {
                    HStack(spacing: 5) {
                        if updateCenter.isChecking { ProgressView().controlSize(.mini) }
                        Text(updateCenter.isChecking ? "同步中…" : "检查更新")
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(updateCenter.isChecking)
            default:
                EmptyView()
            }
        }
        .padding(.horizontal, 26)
        .padding(.top, 20)
        .padding(.bottom, 12)
    }

    private var reloadButton: some View {
        Button { model.reload() } label: {
            Group {
                if model.loading || model.busy {
                    ProgressView().controlSize(.mini)
                } else {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .frame(width: 16, height: 16)
        }
        .buttonStyle(.bordered).controlSize(.small)
        .fixedSize()
        .disabled(!model.connected || model.loading || model.busy)
        .help("重新读取设备设置\n\(deviceReadStatus)")
        .accessibilityLabel("重新读取设备设置")
        .accessibilityHint(Text(deviceReadStatus))
    }

    // MARK: - 五个分页

    private var generalPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            settingsCard("监测展示风格", hint: "控制主监测窗口设备实体的呈现方式") {
                HStack(spacing: 12) {
                    presentationCard(
                        title: "三维实体",
                        subtitle: "可拖动旋转、点击插脚与屏幕交互",
                        selected: !panel.classicDeviceView
                    ) {
                        Image(systemName: "cube.transparent.fill")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(!panel.classicDeviceView ? Color.accentColor : .secondary)
                            .frame(width: 34, height: 34)
                    } action: {
                        panel.setClassicDeviceView(false)
                    }

                    presentationCard(
                        title: "经典平面",
                        subtitle: "静态实拍外观，按需节省图形内存",
                        selected: panel.classicDeviceView
                    ) {
                        ChargerThumbnailView(width: 26, height: 34)
                    } action: {
                        panel.setClassicDeviceView(true)
                    }
                }
            }

            settingsCard("状态栏与采样", hint: "适用于所有已配对设备") {
                HStack(spacing: 12) {
                    Text("读取间隔")
                    Spacer(minLength: 8)
                    pollIntervalPicker
                }
                Divider()
                settingsToggleRow(
                    "状态栏显示实时功率",
                    subtitle: "在菜单栏图标旁显示当前整机输出功率",
                    isOn: Binding(
                        get: { model.showWattsInMenuBar },
                        set: { model.setShowWattsInMenuBar($0) }
                    )
                )
                Divider()
                settingsToggleRow(
                    "状态栏固定宽度（防抖动）",
                    subtitle: "读数位数变化时保持菜单栏图标占位宽度稳定",
                    isOn: Binding(
                        get: { model.fixedMenuBarWidth },
                        set: { model.setFixedMenuBarWidth($0) }
                    ),
                    disabled: !model.showWattsInMenuBar
                )
            }
        }
    }

    private var pollIntervalPicker: some View {
        UnifiedSegmentedControl(
            items: [1.0, 2.0, 3.0, 5.0, 10.0],
            selection: panel.pollInterval,
            horizontalPadding: 10,
            height: 24,
            fontSize: 12,
            label: { "\(Int($0))s" }
        ) { sec in
            panel.setPollInterval(sec)
        }
    }

    private func presentationCard<Icon: View>(title: String, subtitle: String, selected: Bool,
                                              @ViewBuilder icon: () -> Icon,
                                              action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(AppleMotion.control) {
                action()
            }
        } label: {
            HStack(spacing: 12) {
                icon()
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(title).font(Theme.medium.weight(.semibold))
                        if selected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background(selected ? Color.accentColor.opacity(0.10) : Color.primary.opacity(0.03),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(selected ? Color.accentColor.opacity(0.65) : Theme.border, lineWidth: selected ? 1.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var portsPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            settingsCard("端口线材样式", hint: "直接为各端口选择线材样式，随下一次采集保存用于报告对比。") {
                HStack(spacing: 6) {
                    if model.charging.cableLabels?.isEmpty == false {
                        Button("清空") {
                            withAnimation(AppleMotion.control) {
                                model.clearCableLabels()
                            }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    Button {
                        withAnimation(AppleMotion.control) {
                            model.randomizeCableLabels()
                        }
                    } label: {
                        Label("随机模拟线材", systemImage: "shuffle")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            } content: {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                          spacing: 12) {
                    ForEach(1...4, id: \.self) { port in
                        let name = PortData.portName(port)
                        let color = Theme.portColors[port - 1]
                        let currentRaw = cableLabel(port).wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)
                        let matchedStyle = CablePresets.option(matching: currentRaw, port: port)
                        let isPresented = Binding(
                            get: { openCablePopoverPort == port },
                            set: { openCablePopoverPort = $0 ? port : (openCablePopoverPort == port ? nil : openCablePopoverPort) }
                        )

                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 7) {
                                RealisticPortSocket(portIndex: port, active: true, color: color, scale: 0.9)
                                Text(name).fontWeight(.semibold)
                                Spacer(minLength: 4)
                                if let style = matchedStyle {
                                    Text(style.spec)
                                        .font(.system(size: 10.5, weight: .medium).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Theme.cardOn, in: Capsule())
                                }
                            }

                            ZStack {
                                if let style = matchedStyle {
                                    let swatch = Color(red: style.tintRGB.0, green: style.tintRGB.1, blue: style.tintRGB.2)
                                    HStack(spacing: 8) {
                                        RealisticCableAssemblyView(kind: style.materialKind, isUSBA: port == 4)
                                            .frame(maxWidth: .infinity)
                                            .frame(height: 24)
                                        Text(style.textureTag)
                                            .font(.system(size: 10, weight: .medium))
                                            .foregroundStyle(swatch)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2.5)
                                            .background(swatch.opacity(0.12), in: Capsule())
                                            .lineLimit(1)
                                            .fixedSize()
                                    }
                                    .padding(.horizontal, 8)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                    .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.border, lineWidth: 1))
                                } else {
                                    Text("未选线材样式")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                        .background(Color.primary.opacity(0.025), in: RoundedRectangle(cornerRadius: 8))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 8)
                                                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                                                .foregroundStyle(Theme.border)
                                        )
                                }
                            }
                            .frame(height: 36)
                            .animation(AppleMotion.surface, value: matchedStyle?.id)

                            OptionPopoverTrigger(isPresented: isPresented, fullWidth: true) {
                                HStack(spacing: 7) {
                                    if let style = matchedStyle {
                                        RealisticCableSwatch(kind: style.materialKind)
                                            .frame(width: 28, height: 12)
                                        Text(style.code)
                                            .font(.system(size: 12, weight: .semibold))
                                            .lineLimit(1)
                                        Text("· \(style.material)")
                                            .font(.system(size: 11.5))
                                            .foregroundStyle(.primary.opacity(0.76))
                                            .lineLimit(1)
                                    } else if !currentRaw.isEmpty {
                                        Text(currentRaw)
                                            .font(.system(size: 12))
                                            .lineLimit(1)
                                    } else {
                                        Text("选择线材样式")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .accessibilityLabel("\(name) 线材样式")
                            .popover(isPresented: isPresented, arrowEdge: .bottom) {
                                CableStylePickerPopover(port: port, currentValue: currentRaw) { chosen in
                                    cableLabel(port).wrappedValue = chosen
                                }
                            }
                        }
                        .padding(11)
                        .background(.background.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                    }
                }
            }

            settingsCard("自动分段记录", hint: "无需手动开始与停止，带载自动分段，重启时可选续接中断前的数据。") {
                settingsToggleRow(
                    "连接后自动记录充电分段",
                    subtitle: "实时功率波形也会持续写入本地数据库，重启后直接保留最近 30 分钟曲线。",
                    isOn: Binding(
                        get: { model.charging.autoRecordingEnabled },
                        set: { model.preference(\.autoRecordingEnabled).wrappedValue = $0 }
                    )
                )

                if model.charging.autoRecordingEnabled {
                    Divider()
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("空载自动切段")
                            Text("四口连续无输出达到该时长后自动封存本段")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        UnifiedSegmentedControl(
                            items: [3, 5, 10, 15],
                            selection: model.charging.autoSplitIdleMinutes,
                            horizontalPadding: 9,
                            height: 24,
                            fontSize: 12,
                            label: { "\($0) 分钟" }
                        ) { minutes in
                            model.preference(\.autoSplitIdleMinutes).wrappedValue = minutes
                        }
                        .fixedSize()
                    }

                    Divider()
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("重启重连策略")
                            Text("30 分钟内重连同一设备时对未封存段的处理方式")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        UnifiedSegmentedControl(
                            items: RestartResumePolicy.allCases,
                            selection: model.charging.restartResumePolicy,
                            horizontalPadding: 8,
                            height: 24,
                            fontSize: 12,
                            label: \.label
                        ) { policy in
                            model.preference(\.restartResumePolicy).wrappedValue = policy
                        }
                        .fixedSize()
                    }
                }

                Divider()
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("历史自动清理")
                        Text("自动删除超过保留时长的已归档充电记录")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let feedback = model.historyCleanupFeedback {
                            Label(feedback, systemImage: "checkmark.circle.fill")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Theme.ok)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Theme.ok.opacity(0.10), in: Capsule())
                                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .animation(AppleMotion.control, value: model.historyCleanupFeedback)

                    UnifiedSegmentedControl(
                        items: HistoryRetentionDays.allCases,
                        selection: model.historyRetentionDays,
                        horizontalPadding: 9,
                        height: 24,
                        fontSize: 12,
                        label: \.label
                    ) { policy in
                        model.setHistoryRetentionDays(policy)
                    }
                    .fixedSize()
                }
            }
        }
    }

    private var hardwarePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let address = model.deviceAddress {
                settingsCard("硬件概览") {
                    HStack(spacing: 14) {
                        ChargerThumbnailView(width: 44, height: 58)
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 8) {
                                Text(model.deviceName).font(Theme.medium.weight(.semibold))
                                if let fw = model.firmware, !fw.isEmpty {
                                    Text(fw)
                                        .font(.system(size: 11).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                        .padding(.horizontal, 7)
                                        .padding(.vertical, 2)
                                        .background(Theme.cardOn, in: Capsule())
                                }
                            }
                            HStack(spacing: 12) {
                                Text("MAC \(address)")
                                    .monospacedDigit()
                                    .textSelection(.enabled)
                                Text(deviceReadStatus)
                            }
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 4)
                    }
                }
            }

            settingsCard("机身屏幕") {
                HStack(spacing: 6) {
                    Text("息屏时间")
                    Spacer(minLength: 4)
                    ForEach(ScreenTimeout.allCases, id: \.rawValue) { item in
                        chip(item.label,
                             on: s.screenTimeout == item.rawValue,
                             enabled: enabled && s.screenTimeout != nil) {
                            model.setScreenTimeout(item.rawValue)
                        }
                    }
                }
                Divider()
                switchRow("空闲息屏", hint: "没插设备时自动灭屏",
                          value: s.idleScreenOff, enabled: enabled && s.idleScreenOff != nil) {
                    model.setIdleScreenOff($0)
                }
                Divider()
                switchRow("屏幕方向锁", hint: "锁住当前朝向，转动机身不翻转",
                          value: s.screenLock, enabled: enabled && s.screenLock != nil) {
                    model.setScreenLock($0)
                }
                Divider()
                HStack(spacing: 8) {
                    Text("屏幕语言")
                    Spacer(minLength: 4)
                    chip("中文", on: s.language == 1, enabled: enabled && s.language != nil) {
                        model.setLanguage(1)
                    }
                    chip("English", on: s.language == 0, enabled: enabled && s.language != nil) {
                        model.setLanguage(0)
                    }
                }
            }

            settingsCard("供电与快充协议") {
                switchRow("USB-A 小电流模式", hint: "给耳机、手表这类要小电流的设备供电",
                          value: s.usbALowCurrent, enabled: enabled && s.usbALowCurrent != nil) {
                    model.setUSBLowCurrent($0)
                }
                Divider()
                ForEach(1...4, id: \.self) { port in
                    let color = Theme.portColors[port - 1]
                    HStack(spacing: 8) {
                        RealisticPortSocket(portIndex: port, active: s.negotiations[port - 1] != nil, color: color, scale: 0.78)
                        Text(PortData.portName(port))
                            .fontWeight(.semibold)
                            .frame(width: 26, alignment: .leading)
                        Text(s.negotiations[port - 1]?.text ?? "—")
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.cardOn, in: Capsule())
                        Spacer(minLength: 4)
                        ForEach(ProtocolCap.available(onPort: port), id: \.rawValue) { cap in
                            let on = s.protocolOn(cap, port: port)
                            chip(cap.label, on: on == true, enabled: enabled && on != nil) {
                                model.setProtocol(port: port, cap: cap, on: !(on ?? false))
                            }
                        }
                    }
                    if port != 4 { Divider().opacity(0.4) }
                }
            }
        }
    }

    private var automationPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            settingsCard("系统通知提醒", hint: "可控制当前设备的状态变化与定时完成系统通知。") {
                notificationStatusHeader
                if let feedback = model.testNotificationFeedback {
                    Label(feedback, systemImage: "checkmark.circle.fill")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.ok)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Theme.ok.opacity(0.10), in: Capsule())
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }

                if model.deviceAddress != nil {
                    Divider()
                    VStack(alignment: .leading, spacing: 10) {
                        settingsToggleRow("端口开始输出", isOn: model.notification(\.notifyPortChanges))
                        Divider()
                        settingsToggleRow("端口停止输出", isOn: model.notification(\.notifyPortStop))
                        Divider()
                        settingsToggleRow("本机定时关闭完成", isOn: model.notification(\.notifySchedule))
                        Divider()
                        settingsToggleRow("设备异常断连", isOn: model.notification(\.notifyDisconnect))
                        Divider()
                        settingsToggleRow("整机持续低功率", isOn: model.notification(\.notifyLowPower))
                        if model.charging.notifyLowPower {
                            HStack(spacing: 6) {
                                Text("低于").foregroundStyle(.secondary)
                                TextField("功率", value: model.preference(\.lowWatts), format: .number)
                                    .frame(width: 56).textFieldStyle(.roundedBorder)
                                    .accessibilityLabel("功率阈值，瓦")
                                Text("W，持续").foregroundStyle(.secondary)
                                TextField("持续时间", value: model.preference(\.lowSeconds), format: .number)
                                    .frame(width: 60).textFieldStyle(.roundedBorder)
                                    .accessibilityLabel("持续时间，秒")
                                Text("秒触发").foregroundStyle(.secondary)
                                Spacer(minLength: 0)
                            }
                            .controlSize(.small)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: 8))
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                        Divider()
                        settingsToggleRow("采集与自动摘要完成", isOn: model.notification(\.notifyCapture))
                    }
                    .animation(AppleMotion.surface, value: model.charging.notifyLowPower)
                }
            }
            .onAppear {
                Task { await model.refreshNotificationPermission(for: model.deviceAddress ?? "app") }
            }
            .task(id: appearsActive) {
                if appearsActive { await model.refreshNotificationPermission(for: model.deviceAddress ?? "app") }
            }

            if let address = model.deviceAddress {
                settingsCard("充电器硬件倒计时", hint: "蓝牙写入后由充电器执行。断网、蓝牙断开或退出后仍有效。") {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                              spacing: 10) {
                        ForEach(1...4, id: \.self) { port in
                            let current = s.countdowns[port - 1]
                            let active = (current ?? 0) > 0
                            let color = Theme.portColors[port - 1]
                            let isPresented = Binding(
                                get: { openCountdownPopoverPort == port },
                                set: { openCountdownPopoverPort = $0 ? port : (openCountdownPopoverPort == port ? nil : openCountdownPopoverPort) }
                            )
                            HStack(spacing: 8) {
                                RealisticPortSocket(portIndex: port, active: active, color: color, scale: 0.8)
                                Text(PortData.portName(port)).fontWeight(.semibold)
                                Spacer(minLength: 4)
                                OptionPopoverTrigger(isPresented: isPresented, disabled: !enabled) {
                                    Text(current.map { $0 > 0 ? CountdownOption.label($0) : "未启用" } ?? missingValue)
                                        .font(.system(size: 12, weight: active ? .semibold : .regular).monospacedDigit())
                                        .foregroundStyle(active ? Color.primary : .secondary)
                                }
                                .accessibilityLabel("\(PortData.portName(port)) 定时断电")
                                .popover(isPresented: isPresented, arrowEdge: .bottom) {
                                    CountdownPickerPopover(port: port, currentMinutes: current) { minutes in
                                        model.setCountdown(port: port, minutes: minutes)
                                    }
                                }
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background(.background.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                        }
                    }
                }

                settingsCard("本机定时关闭", hint: "无需联网。Mac 须保持唤醒且 CukControl 运行。") {
                    ClockScheduleView(schedule: schedule, device: address)
                }
            }
        }
    }

    private var aboutPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage ?? NSImage())
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 4) {
                    Text(BuildInfo.appName)
                        .font(Theme.large.weight(.semibold))
                    Text("版本 \(BuildInfo.version) · \(BuildInfo.appSubtitle)")
                        .font(Theme.small.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
                ChargerThumbnailView(width: 42, height: 56)
            }
            .padding(16)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))

            settingsCard("GitHub Release 同步与更新") {
                HStack(spacing: 8) {
                    updateSyncBadge
                    Spacer(minLength: 4)
                    if let checkedAt = updateCenter.lastCheckedAt {
                        Text("上次检查 \(checkedAt.formatted(date: .omitted, time: .shortened))")
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
                Divider()
                settingsToggleRow(
                    "启动时自动检查 GitHub Release",
                    isOn: Binding(
                        get: { model.checkUpdatesOnStart },
                        set: { model.setCheckUpdatesOnStart($0) }
                    )
                )
                Divider()
                settingsToggleRow(
                    "发现新版本时应用内弹窗提醒",
                    subtitle: "检测到 GitHub 新版本时，在主界面内弹出更新提示卡片",
                    isOn: Binding(
                        get: { model.notifyUpdates },
                        set: { model.setNotifyUpdates($0) }
                    )
                )

                if let rel = updateCenter.latestRelease {
                    Divider()
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text("最新 Release · \(rel.version)")
                                .fontWeight(.semibold)
                            if let dateText = updateCenter.formattedPublishDate(rel.publishedAt) {
                                Text(dateText)
                                    .font(.system(size: 11).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Button(updateCenter.availableRelease != nil ? "查看更新通知" : "发行说明") {
                                model.presentingUpdateNotice = true
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .fixedSize()

                            if let newer = updateCenter.availableRelease {
                                Button {
                                    updateCenter.install(newer)
                                } label: {
                                    HStack(spacing: 5) {
                                        if updateCenter.installing { ProgressView().controlSize(.mini) }
                                        Text(updateCenter.installing ? "正在安装…" : "下载并安装")
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                                .fixedSize()
                                .disabled(updateCenter.installing)
                            }
                        }

                        if let notes = rel.notes.map(plainReleaseSummary), !notes.isEmpty {
                            Text(notes)
                                .font(.system(size: 11.5))
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.background.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                }
            }

            settingsCard("相关链接") {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                    spacing: 10
                ) {
                    settingsLinkTile(
                        title: "GitHub 仓库",
                        systemImage: "chevron.left.forwardslash.chevron.right",
                        trailingSymbol: "arrow.up.right"
                    ) {
                        NSWorkspace.shared.open(UpdateChecker.projectURL)
                    }
                    settingsLinkTile(
                        title: "发行版本",
                        systemImage: "shippingbox",
                        trailingSymbol: "arrow.up.right"
                    ) {
                        NSWorkspace.shared.open(UpdateChecker.releasesURL)
                    }
                    settingsLinkTile(
                        title: "问题反馈",
                        systemImage: "exclamationmark.bubble",
                        trailingSymbol: "arrow.up.right"
                    ) {
                        NSWorkspace.shared.open(UpdateChecker.issuesURL)
                    }
                    settingsLinkTile(
                        title: "重新查看新手引导",
                        systemImage: "sparkles",
                        trailingSymbol: "chevron.right"
                    ) {
                        model.onShowOnboarding?()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var updateSyncBadge: some View {
        switch updateCenter.state {
        case .idle:
            Label("GitHub Release · 当前 \(BuildInfo.version)", systemImage: "arrow.triangle.2.circlepath")
                .foregroundStyle(.secondary)
        case .checking:
            HStack(spacing: 6) {
                ProgressView().controlSize(.mini)
                Text("正在同步 GitHub Release…").foregroundStyle(.secondary)
            }
        case .upToDate(let rel):
            Label("已是最新（\(rel.version)）", systemImage: "checkmark.circle.fill")
                .foregroundStyle(Theme.ok)
        case .newer(let rel):
            Label("发现新版本 \(rel.version)", systemImage: "arrow.down.circle.fill")
                .foregroundStyle(Color.accentColor)
                .fontWeight(.medium)
        case .failed(let msg):
            Label(msg, systemImage: "exclamationmark.triangle")
                .foregroundStyle(Theme.bad)
                .lineLimit(1)
        }
    }

    // MARK: - 通用卡片与控件

    @ViewBuilder
    private var notificationStatusHeader: some View {
        HStack(spacing: 8) {
            switch model.notificationAuthStatus {
            case .authorized, .provisional, .ephemeral:
                Label("系统通知已允许", systemImage: "checkmark.circle.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.ok)
            case .denied:
                Label("系统通知未允许", systemImage: "bell.slash.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Theme.bad)
                Button("打开系统设置") {
                    if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            default:
                Label("首次开启将请求通知权限", systemImage: "bell.badge")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button("发送测试通知") {
                model.onSendTestNotification?()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .fixedSize()

            if model.deviceAddress != nil {
                let allEnabled = model.charging.notifyPortChanges && model.charging.notifyPortStop
                    && model.charging.notifySchedule && model.charging.notifyDisconnect
                    && model.charging.notifyLowPower && model.charging.notifyCapture
                Button(allEnabled ? "全部关闭" : "全部开启") {
                    model.setAllDeviceNotifications(!allEnabled)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .fixedSize()
            }
        }
    }

    private func settingsToggleRow(
        _ title: String,
        subtitle: String? = nil,
        badge: String? = nil,
        isOn: Binding<Bool>,
        disabled: Bool = false
    ) -> some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(title)
                    if let badge {
                        Text(badge)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Toggle("", isOn: isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .disabled(disabled)
                .accessibilityLabel(title)
        }
    }

    private func settingsLinkTile(
        title: String,
        systemImage: String,
        trailingSymbol: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 16)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Image(systemName: trailingSymbol)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background.opacity(0.55), in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.border, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func plainReleaseSummary(_ raw: String) -> String {
        raw
            .components(separatedBy: .newlines)
            .map { line in
                var text = line.trimmingCharacters(in: .whitespacesAndNewlines)
                while text.hasPrefix("#") {
                    text.removeFirst()
                }
                return text
                    .replacingOccurrences(of: "`", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }

    private func settingsCard<C: View>(_ title: String, hint: String? = nil,
                                       @ViewBuilder content: () -> C) -> some View {
        settingsCard(title, hint: hint, trailing: { EmptyView() }, content: content)
    }

    private func settingsCard<C: View, T: View>(_ title: String, hint: String? = nil,
                                                @ViewBuilder trailing: () -> T,
                                                @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Text(title)
                    .font(Theme.medium.weight(.semibold))
                if let hint {
                    Image(systemName: "info.circle")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .help(hint)
                        .accessibilityLabel(hint)
                }
                Spacer(minLength: 4)
                trailing()
            }
            .padding(.leading, 4)
            VStack(alignment: .leading, spacing: 10) {
                content()
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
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

    private func switchRow(_ title: String, hint: String,
                           value: Bool?, enabled: Bool,
                           set: @escaping (Bool) -> Void) -> some View {
        let missing = value == nil && model.connected && !model.loading
        return settingsToggleRow(
            title,
            subtitle: hint,
            badge: missing ? "未读到" : nil,
            isOn: Binding(get: { value ?? false }, set: { set($0) }),
            disabled: !enabled
        )
        .help(hint)
        .accessibilityHint(Text(missing ? "暂未读到此项。\(hint)" : hint))
    }

    private func chip(_ title: String, on: Bool, enabled: Bool,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: on ? .semibold : .regular))
                .foregroundStyle(on ? Color.accentColor : .primary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(on ? Color.accentColor.opacity(0.12) : Theme.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(on ? Color.accentColor.opacity(0.55) : Theme.border, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    private var missingValue: String {
        if !model.connected { return "—" }
        return model.loading ? "读取中…" : "暂未读到"
    }

    private var deviceReadStatus: String {
        if !model.connected { return "连接后可读取" }
        if model.busy { return "正在写入并回读…" }
        if model.loading { return "正在读取…" }
        if s.loadedCount == 0 { return "未读到设置，可重新读取" }
        return "已读取 \(s.loadedCount) 项"
    }
}

// MARK: - 窗口

final class SettingsController: NSObject, NSWindowDelegate {
    static let shared = SettingsController()

    let model = SettingsModel()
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
    var onCheckUpdatesOnStartChanged: ((Bool) throws -> Void)? {
        get { model.onCheckUpdatesOnStartChanged }
        set { model.onCheckUpdatesOnStartChanged = newValue }
    }
    var onNotifyUpdatesChanged: ((Bool) throws -> Void)? {
        get { model.onNotifyUpdatesChanged }
        set { model.onNotifyUpdatesChanged = newValue }
    }
    var onHistoryRetentionChanged: ((HistoryRetentionDays, @escaping (Result<Int, Error>) -> Void) throws -> Void)? {
        get { model.onHistoryRetentionChanged }
        set { model.onHistoryRetentionChanged = newValue }
    }
    var onShowWattsInMenuBarChanged: ((Bool) throws -> Void)? {
        get { model.onShowWattsInMenuBarChanged }
        set { model.onShowWattsInMenuBarChanged = newValue }
    }
    var onFixedMenuBarWidthChanged: ((Bool) throws -> Void)? {
        get { model.onFixedMenuBarWidthChanged }
        set { model.onFixedMenuBarWidthChanged = newValue }
    }
    var onSendTestNotification: (() -> Void)? {
        get { model.onSendTestNotification }
        set { model.onSendTestNotification = newValue }
    }
    var onShowOnboarding: (() -> Void)? {
        get { model.onShowOnboarding }
        set { model.onShowOnboarding = newValue }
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
        let name = device?.profile.displayName ?? "未选择设备"
        let connected = device?.snapshot.connected ?? false
        let addressChanged = model.deviceAddress != id
        if addressChanged {
            model.charging = device?.profile.charging ?? ChargingPreferences()
            model.chargingError = nil
        }
        model.firmware = device?.snapshot.firmware
        if addressChanged || session !== nextSession || (model.connected && !connected) {
            bindingID = UUID()
            session = nextSession
            model.deviceAddress = id
            model.switchNotificationDevice(to: id)
            model.settings = DeviceSettings()
            model.error = nil
            model.loading = false
            model.busy = false
        }
        if model.deviceName != name { model.deviceName = name }
        if model.connected != connected { model.connected = connected }
    }

    func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule,
              tab: SettingsTab? = nil, openUpdateNotice: Bool = false) {
        attach(device)
        if let tab {
            model.selectedTab = (device == nil && (tab == .ports || tab == .hardware)) ? .general : tab
        } else if device == nil, model.selectedTab == .ports || model.selectedTab == .hardware {
            model.selectedTab = .general
        }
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
        if openUpdateNotice {
            model.presentingUpdateNotice = true
        }
    }

    private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -> NSWindow {
        let host = FirstMouseHostingView(rootView: SettingsView(model: model, panel: panelModel, schedule: schedule,
                                                               onClose: { [weak self] in
            self?.window?.performClose(nil)
        }))
        hosting = host

        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 760, height: 620),
                           styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                           backing: .buffered,
                           defer: false)
        win.title = "\(BuildInfo.appName) · 设置"
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.contentMinSize = NSSize(width: 680, height: 520)
        win.contentMaxSize = NSSize(width: 920, height: 820)
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.level = .normal
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self
        win.contentView = host
        return win
    }

    private func fitWindow() {
        guard let win = window, let screen = win.screen ?? NSScreen.main else { return }
        let visible = screen.visibleFrame.insetBy(dx: 8, dy: 8)
        var frame = win.frame
        frame.size.width = min(max(frame.width, 680), min(920, visible.width))
        frame.size.height = min(max(frame.height, 520), visible.height)
        frame.origin.x = min(max(win.frame.minX, visible.minX), visible.maxX - frame.width)
        frame.origin.y = min(max(win.frame.maxY - frame.height, visible.minY), visible.maxY - frame.height)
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
