#if os(macOS)
import AppKit
import CuktechCore
import CuktechBle
import ServiceManagement
import UserNotifications

/// 菜单栏那一格 + 右键菜单 + 面板的接线员。
/// 与 M0 的 AppDelegate 同一风格：不标 @MainActor，靠所有入口都在主线程
/// （AppKit 回调、菜单动作与蓝牙快照事件）。
final class TrayController: NSObject, UNUserNotificationCenterDelegate {
    var settings: AppSettings
    let log: LogFile
    private let statusItem: NSStatusItem
    let panel = PanelController()

    var devices: [String: TrayDevice] = [:]
    let schedule: ClockSchedule
    private var snapshot: DeviceSnapshot { activeDevice?.snapshot ?? DeviceSnapshot() }
    private var statusLineItem: NSMenuItem!
    private let deviceMenuItem = NSMenuItem(title: "设备", action: nil, keyEquivalent: "")
    private var wattsItem: NSMenuItem!
    /// 右键菜单里的「面板始终在最前」勾选项。
    private var alwaysOnTopItem: NSMenuItem!
    /// 右键菜单里的「菜单栏固定宽度」与「面板玻璃质感」勾选项。
    private var fixedWidthItem: NSMenuItem!
    /// 上次真正画到菜单栏上的内容指纹。读数每 400ms 刷一次，没变就不重画 ——
    /// 每次改 attributedTitle 都会让菜单栏重排，观感上就是那一格在抖。
    private var lastRenderedTitleKey: String?
    /// 系统唤醒重连的限速时间戳：屏幕反复亮灭时会连着发好几条 didWake。
    private var lastWakeReconnect: Date?
    private var wakeReconnectTask: Task<Void, Never>?
    /// 右键菜单。左键不弹它——左键直接开面板（README 一直是这么写的，
    /// 之前把 menu 挂死在 statusItem 上，结果左键点出来的是菜单，面板反而要再点一次）。
    private let statusMenu = NSMenu()

    // MARK: - 更新检查

    private var checkUpdateItem: NSMenuItem!
    private var checkUpdatesOnStartItem: NSMenuItem!
    private var loginAtStartupItem: NSMenuItem!
    /// 最近查到的新版本号；空串表示暂无新版提示。
    private var newVersion = ""
    private var notifiedUpdateVersion: String?
    private var scheduleFeedbackID: UUID?
    init(settings: AppSettings) {
        self.settings = settings
        self.schedule = ClockSchedule(rules: settings.clockRules)
        self.log = LogFile(url: AppSettings.logURL)
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()
        buildMenu()
        schedule.onFeedback = { [weak self] in self?.showScheduleFeedback($0) }
        schedule.onConfirmed = { [weak self] rule in
            guard let self, let device = self.devices[rule.device], device.profile.charging?.notifySchedule == true else { return }
            let name = rule.port.map { device.profile.displayPortName($0) } ?? rule.target
            self.notify(device, "\(name) 定时关闭完成")
        }
        SettingsController.shared.onChargingPreferences = { [weak self] id, preferences in
            try self?.setChargingPreferences(id, preferences)
        }
        SettingsController.shared.model.checkUpdatesOnStart = settings.checkUpdatesOnStart
        SettingsController.shared.model.notifyUpdates = settings.notifyUpdates
        SettingsController.shared.model.showWattsInMenuBar = settings.showWattsInMenuBar
        SettingsController.shared.model.fixedMenuBarWidth = settings.fixedMenuBarWidth
        SettingsController.shared.onCheckUpdatesOnStartChanged = { [weak self] enabled in
            guard let self else { return }
            try self.saveSettings { $0.checkUpdatesOnStart = enabled }
            self.checkUpdatesOnStartItem.state = enabled ? .on : .off
        }
        SettingsController.shared.onNotifyUpdatesChanged = { [weak self] enabled in
            guard let self else { return }
            try self.saveSettings { $0.notifyUpdates = enabled }
        }
        SettingsController.shared.onShowWattsInMenuBarChanged = { [weak self] enabled in
            guard let self else { return }
            try self.saveSettings { $0.showWattsInMenuBar = enabled }
            self.wattsItem.state = enabled ? .on : .off
            self.applyStatusItemLength()
            self.updateTitle(force: true)
        }
        SettingsController.shared.onFixedMenuBarWidthChanged = { [weak self] enabled in
            guard let self else { return }
            try self.saveSettings { $0.fixedMenuBarWidth = enabled }
            self.fixedWidthItem.state = enabled ? .on : .off
            self.applyStatusItemLength()
            self.updateTitle(force: true)
        }
        SettingsController.shared.onSendTestNotification = { [weak self] in
            self?.sendTestNotification()
        }
        SettingsController.shared.onShowOnboarding = { [weak self] in
            self?.showOnboarding()
        }
        Task { @MainActor [weak self] in
            UpdateCenter.shared.onCheckCompleted = { outcome, automatically in
                self?.afterUpdateCheck(outcome, automatically: automatically)
            }
        }
        UNUserNotificationCenter.current().delegate = self
        wireStatusItemButton()
        wirePanel()
        // 按配置恢复「始终在最前」。此时面板还没弹出来过（window 是 nil），
        // PanelController 会记住这个值，等 show 的时候补上。
        panel.setAlwaysOnTop(settings.alwaysOnTop)
        SettingsController.shared.onLog = { [weak self] line in self?.log.write(line) }
        applyStatusItemLength()
        updateTitle(force: true)
    }

    // MARK: - 生命周期

    func start() {
        log.write("[tray] 启动 version=\(BuildInfo.version)")
        loadDevices()
        schedule.save = { [weak self] rules in try self?.saveSettings { $0.clockRules = rules } }
        schedule.connectedSession = { [weak self] id in
            guard let device = self?.devices[id], device.snapshot.connected else { return nil }
            return device.session
        }
        schedule.resume()

        // 合盖/睡眠回来后，BLE 连接基本已经废了（GATT 句柄失效、peripheral 还在
        // "connected" 状态但读写全超时），macOS 自己不会帮我们重连。
        // 这里主动重连一次，比让用户盯着不动的读数去手点强。
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(didWake),
            name: NSWorkspace.didWakeNotification,
            object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(willSleep), name: NSWorkspace.willSleepNotification, object: nil)
        NotificationCenter.default.addObserver(
            self, selector: #selector(timeZoneChanged), name: .NSSystemTimeZoneDidChange, object: nil)

        if settings.checkUpdatesOnStart {
            DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
                self?.performUpdateCheck(automatically: true)
            }
        }
    }

    @MainActor func shutdown() async {
        NSWorkspace.shared.notificationCenter.removeObserver(self)
        NotificationCenter.default.removeObserver(self)
        WizardController.closeAll()
        OnboardingController.closeAll()
        wakeReconnectTask?.cancel()
        wakeReconnectTask = nil
        schedule.suspend()
        for device in devices.values { stop(device) }
        for device in devices.values { await device.retiring?.value }
        panel.model.flushCaptureWrites()
        log.write("[tray] 退出")
        log.flush()
    }

    // MARK: - 菜单栏标题

    private static let menuBarPortColors: [NSColor] = [
        NSColor(srgbRed: 0.23, green: 0.48, blue: 0.85, alpha: 1),
        NSColor(srgbRed: 0.12, green: 0.59, blue: 0.53, alpha: 1),
        NSColor(srgbRed: 0.78, green: 0.48, blue: 0.18, alpha: 1),
        NSColor(srgbRed: 0.57, green: 0.43, blue: 0.76, alpha: 1),
    ]

    /// 按实机面板绘制微缩四口指示图标：有输出的端口实时点亮对应色彩。
    private static func makeMenuBarFaceplateIcon(activePorts: [Bool], connected: Bool, hasUpdate: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 17, height: 17), flipped: false) { _ in
            let body = NSRect(x: 2.5, y: 1.5, width: 12, height: 14)
            let bodyPath = NSBezierPath(roundedRect: body, xRadius: 3.2, yRadius: 3.2)
            NSColor.labelColor.withAlphaComponent(connected ? 0.09 : 0.04).setFill()
            bodyPath.fill()
            NSColor.labelColor.withAlphaComponent(connected ? 0.82 : 0.38).setStroke()
            bodyPath.lineWidth = 1.15
            bodyPath.stroke()

            let slotRects = [
                NSRect(x: 5.3, y: 12.1, width: 6.4, height: 1.5),
                NSRect(x: 5.3, y: 9.4, width: 6.4, height: 1.5),
                NSRect(x: 5.3, y: 6.7, width: 6.4, height: 1.5),
                NSRect(x: 5.1, y: 3.4, width: 6.8, height: 2.1),
            ]
            for index in 0..<4 {
                let rect = slotRects[index]
                let radius: CGFloat = index == 3 ? 0.6 : 0.75
                let path = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
                let active = connected && index < activePorts.count && activePorts[index]
                if active {
                    menuBarPortColors[index].setFill()
                } else {
                    NSColor.labelColor.withAlphaComponent(connected ? 0.28 : 0.14).setFill()
                }
                path.fill()
            }

            if !connected {
                let slash = NSBezierPath()
                slash.move(to: NSPoint(x: 3.6, y: 3.1))
                slash.line(to: NSPoint(x: 13.4, y: 13.4))
                slash.lineWidth = 1.25
                slash.lineCapStyle = .round
                NSColor.labelColor.withAlphaComponent(0.62).setStroke()
                slash.stroke()
            }

            if hasUpdate {
                let dotRect = NSRect(x: 11.6, y: 11.6, width: 4.8, height: 4.8)
                let dotPath = NSBezierPath(ovalIn: dotRect)
                NSColor.windowBackgroundColor.withAlphaComponent(0.85).setStroke()
                dotPath.lineWidth = 1.2
                dotPath.stroke()
                NSColor.systemRed.setFill()
                dotPath.fill()
            }
            return true
        }
        image.isTemplate = false
        return image
    }

    /// 为微缩四口图标、功率数字、单位预留固定宽度。
    private static let fixedMenuBarLength: CGFloat = 78
    private static let fixedMenuBarMultiLength: CGFloat = 86

    /// 按设置决定菜单栏宽度。
    private func applyStatusItemLength() {
        let fixed = settings.fixedMenuBarWidth && settings.showWattsInMenuBar
        if fixed {
            let multi = settings.devices.count > 1
            statusItem.length = multi ? Self.fixedMenuBarMultiLength : Self.fixedMenuBarLength
        } else {
            statusItem.length = NSStatusItem.variableLength
        }
    }

    /// 把当前 snapshot 画到菜单栏。
    func updateTitle(force: Bool = false) {
        guard let button = statusItem.button else { return }
        let all = settings.devices.compactMap { devices[$0.id] }
        let online = all.filter { $0.snapshot.connected }
        let readings = online.compactMap { $0.snapshot.measuredTotalWatts }
        let watts = !online.isEmpty && readings.count == online.count ? readings.reduce(0, +) : nil
        let multi = all.count > 1
        let summary = watts.map(WattStyle.text) ?? "—"
        let lines = all.map { device in
            "\(device.profile.label) · \(device.snapshot.connected ? device.snapshot.totalText : device.profile.enabled ? "未连接" : "已停用")"
        }
        let heading = multi ? "在线设备合计 \(summary)（\(online.count)/\(all.count) 台）" : lines.first ?? "未配对"
        let tip = ([BuildInfo.appName + " · " + heading] + (multi ? lines : [])).joined(separator: "\n")
        let flagged = !newVersion.isEmpty
        let tooltip = flagged ? tip + "\n有新版本 \(newVersion)" : tip
        button.setAccessibilityLabel(tooltip)

        let connected = !online.isEmpty
        let activePorts: [Bool] = (0..<4).map { index in
            online.contains { device in
                let snap = device.snapshot
                guard snap.ports.indices.contains(index) else { return false }
                let port = snap.ports[index]
                return port.enabled && port.hasData && !snap.isMergedPassenger(port) && !port.idle && port.watts > 0.05
            }
        }
        let portMask = activePorts.enumerated().reduce(0) { $0 | ($1.element ? (1 << $1.offset) : 0) }
        let faceplateIcon = Self.makeMenuBarFaceplateIcon(activePorts: activePorts, connected: connected, hasUpdate: flagged)

        if !settings.showWattsInMenuBar {
            let key = "icon|\(connected)|\(portMask)|\(flagged)|\(tooltip)"
            guard force || key != lastRenderedTitleKey else { return }
            lastRenderedTitleKey = key
            button.image = faceplateIcon
            button.imageScaling = .scaleNone
            button.imagePosition = .imageOnly
            button.attributedTitle = NSAttributedString(string: "")
            button.toolTip = tooltip
            return
        }

        let numberText: String
        let unitText: String?
        var color: NSColor?

        if let watts {
            numberText = (multi ? "Σ" : "") + WattStyle.format(watts)
            unitText = "W"
            if watts > 0.05 {
                let c = WattStyle.total(watts)
                color = NSColor(srgbRed: c.r, green: c.g, blue: c.b, alpha: 1)
            }
        } else {
            numberText = all.isEmpty ? "未配对" : (multi ? "Σ—" : "—")
            unitText = nil
        }

        let colorKey = color.map {
            "\($0.redComponent),\($0.greenComponent),\($0.blueComponent)"
        } ?? "auto"
        let key = "\(numberText)|\(unitText ?? "")|\(connected)|\(portMask)|\(colorKey)|\(statusItem.length)|\(flagged)|\(tooltip)"
        guard force || key != lastRenderedTitleKey else { return }
        lastRenderedTitleKey = key

        button.image = faceplateIcon
        button.imageScaling = .scaleNone
        button.imagePosition = .imageLeading
        button.imageHugsTitle = true

        let digitSize: CGFloat = (multi && settings.fixedMenuBarWidth) ? 11 : 12.5
        let unitSize: CGFloat = (multi && settings.fixedMenuBarWidth) ? 9.5 : 10.5
        var numberAttrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: digitSize, weight: .semibold),
        ]
        if let color {
            numberAttrs[.foregroundColor] = color
        }
        let title = NSMutableAttributedString(string: numberText, attributes: numberAttrs)

        if let unitText {
            var unitAttrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: unitSize, weight: .medium),
            ]
            unitAttrs[.foregroundColor] = color ?? NSColor.secondaryLabelColor
            title.append(NSAttributedString(string: "\u{200A}\(unitText)", attributes: unitAttrs))
        }
        button.attributedTitle = title
        button.toolTip = tooltip
    }

    func refreshMenuStatus() {
        guard let device = activeDevice else {
            statusLineItem.title = "还没配对"
            return
        }
        let status = snapshot.connected
            ? snapshot.headline
            : (snapshot.error.map { "没连上：" + $0 } ?? snapshot.status)
        statusLineItem.title = "\(device.profile.label) · \(status)"
    }

    private func showScheduleFeedback(_ message: String) {
        let id = UUID()
        scheduleFeedbackID = id
        statusLineItem.title = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in
            guard let self, self.scheduleFeedbackID == id else { return }
            self.scheduleFeedbackID = nil
            self.refreshMenuStatus()
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list]
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let kind = response.notification.request.content.userInfo["kind"] as? String
        if kind == "app-update" {
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.panel.close()
                SettingsController.shared.show(panelModel: self.panel.model, device: self.activeDevice,
                                               schedule: self.schedule, tab: .about, openUpdateNotice: true)
            }
        }
        completionHandler()
    }

    func notify(_ device: TrayDevice, _ message: String) {
        let content = UNMutableNotificationContent()
        content.title = device.profile.displayName
        content.body = message
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { [log, address = device.profile.id] error in
            guard let error else { return }
            log.write("[notify] \(error.localizedDescription)")
            DispatchQueue.main.async {
                SettingsController.shared.model.notificationFailed(error, for: address)
            }
        }
    }

    func sendTestNotification() {
        let targetKey = activeDevice?.profile.id ?? "app"
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
                await SettingsController.shared.model.refreshNotificationPermission(for: targetKey)
                guard granted else { return }
                let content = UNMutableNotificationContent()
                content.title = "\(BuildInfo.appName) 通知测试"
                content.body = "系统通知已就绪，端口启停、定时关闭、异常断连与版本更新将按设置提醒"
                content.sound = .default
                let request = UNNotificationRequest(identifier: "test-\(UUID().uuidString)", content: content, trigger: nil)
                UNUserNotificationCenter.current().add(request) { [weak self] error in
                    guard let self else { return }
                    DispatchQueue.main.async {
                        if let error {
                            self.log.write("[notify] 测试通知失败：\(error.localizedDescription)")
                            SettingsController.shared.model.notificationFailed(error, for: targetKey)
                        } else {
                            self.log.write("[notify] 测试通知已发送")
                            SettingsController.shared.model.markTestNotificationSent()
                        }
                    }
                }
            } catch {
                self.log.write("[notify] 请求通知权限失败：\(error.localizedDescription)")
                SettingsController.shared.model.notificationFailed(error, for: targetKey)
            }
        }
    }

    func observeCharging(_ device: TrayDevice, previous: DeviceSnapshot, options: ChargingPreferences) {
        let current = device.snapshot
        guard current.connected else {
            device.lowPower = nil
            if previous.connected, let reason = current.error, options.notifyDisconnect {
                let detail = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                notify(device, detail.isEmpty ? "蓝牙连接意外断开" : "蓝牙连接意外断开（\(detail)）")
            }
            return
        }
        if (options.notifyPortChanges || options.notifyPortStop), previous.connected {
            var changes: [String] = []
            for port in current.ports {
                let old = previous.ports[port.zeroBasedIndex]
                guard (!old.enabled || old.hasData) && (!port.enabled || port.hasData),
                      !current.isMergedPassenger(port), !previous.isMergedPassenger(old) else { continue }
                let active = port.enabled && !port.idle && port.watts > 0
                let wasActive = old.enabled && !old.idle && old.watts > 0
                if active != wasActive {
                    let shared = port.index >= 3 && (current.pairMerged || previous.pairMerged)
                    let label = shared ? DeviceSnapshot.mergedPairName : device.profile.displayPortName(port.index)
                    if active && options.notifyPortChanges {
                        changes.append(label + " 开始输出")
                    } else if !active && options.notifyPortStop {
                        changes.append(label + " 停止输出")
                    }
                }
            }
            if !changes.isEmpty { notify(device, changes.joined(separator: "、")) }
        }
        guard options.notifyLowPower, let watts = current.measuredTotalWatts, watts < options.lowWatts,
              let now = current.ports.compactMap(\.sampledUptime).max() else {
            device.lowPower = nil
            return
        }
        let gap = device.captureID == nil ? settings.pollInterval * 1.5 : CaptureAccumulator.maximumSampleGap
        if device.lowPower == nil || now - (previous.ports.compactMap(\.sampledUptime).max() ?? now) > gap {
            device.lowPower = (now, false)
        }
        if let low = device.lowPower, !low.notified, now - low.since >= Double(options.lowSeconds) {
            device.lowPower?.notified = true
            notify(device, "整机输出已连续 \(options.lowSeconds) 秒低于 \(WattStyle.text(options.lowWatts))")
        }
    }

    // MARK: - 菜单

    private func buildMenu() {
        let menu = statusMenu
        menu.autoenablesItems = false

        statusLineItem = NSMenuItem(title: "正在启动…", action: nil, keyEquivalent: "")
        statusLineItem.isEnabled = false
        menu.addItem(statusLineItem)
        menu.addItem(.separator())

        menu.addItem(item("显示功率面板", #selector(showPanel)))
        menu.addItem(item("打开监测窗口", #selector(showDashboard)))
        menu.addItem(item("设备设置与定时…", #selector(showSettings)))
        menu.addItem(item("重新连接", #selector(reconnect)))
        menu.addItem(deviceMenuItem)
        menu.addItem(.separator())

        wattsItem = item("菜单栏显示功率数字", #selector(toggleWatts))
        wattsItem.state = settings.showWattsInMenuBar ? .on : .off
        menu.addItem(wattsItem)

        alwaysOnTopItem = item("面板始终在最前", #selector(toggleAlwaysOnTop))
        alwaysOnTopItem.state = settings.alwaysOnTop ? .on : .off
        menu.addItem(alwaysOnTopItem)

        fixedWidthItem = item("菜单栏固定宽度", #selector(toggleFixedMenuBarWidth))
        fixedWidthItem.state = settings.fixedMenuBarWidth ? .on : .off
        menu.addItem(fixedWidthItem)

        menu.addItem(.separator())
        menu.addItem(item("打开日志", #selector(openLog)))
        menu.addItem(item("显示配置文件", #selector(showConfig)))
        menu.addItem(.separator())

        checkUpdateItem = item("检查更新…", #selector(checkUpdates))
        menu.addItem(checkUpdateItem)
        checkUpdatesOnStartItem = item("启动时自动检查更新", #selector(toggleCheckUpdatesOnStart))
        checkUpdatesOnStartItem.state = settings.checkUpdatesOnStart ? .on : .off
        menu.addItem(checkUpdatesOnStartItem)
        loginAtStartupItem = item("登录时启动 CukControl", #selector(toggleLoginAtStartup))
        menu.addItem(loginAtStartupItem)
        refreshLoginAtStartupItem()
        menu.addItem(item("安装到应用程序…", #selector(installApp)))

        menu.addItem(.separator())
        menu.addItem(item("新手引导…", #selector(showOnboarding)))
        menu.addItem(item("关于 \(BuildInfo.appName)", #selector(showAbout)))
        menu.addItem(.separator())
        menu.addItem(item("退出 \(BuildInfo.appName)", #selector(quit)))

    }

    /// 左键开面板、右键弹菜单。不设 `statusItem.menu`，否则左键永远只有菜单。
    private func wireStatusItemButton() {
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(statusItemClicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc private func statusItemClicked() {
        let event = NSApp.currentEvent
        let isSecondary = event?.type == .rightMouseUp
            || (event?.modifierFlags.contains(.control) ?? false)
        if isSecondary {
            // 右键是「要菜单」，面板留着会被菜单压住还挡视线，先收起来
            panel.close()
            refreshDeviceMenu()
            // 临时挂上菜单再点一次，让 AppKit 把它弹在正确位置；弹完立刻摘掉
            statusItem.menu = statusMenu
            statusItem.button?.performClick(nil)
            statusItem.menu = nil
        } else {
            panel.toggle(relativeTo: statusItem.button)
        }
    }

    private func item(_ title: String, _ action: Selector) -> NSMenuItem {
        let mi = NSMenuItem(title: title, action: action, keyEquivalent: "")
        mi.target = self
        return mi
    }

    private func refreshDeviceMenu() {
        let choices = NSMenu()
        for profile in settings.devices {
            let summary = !profile.enabled ? "已停用" : devices[profile.id].flatMap {
                $0.snapshot.connected ? $0.snapshot.totalText : nil
            } ?? "未连接"
            let entry = item("\(profile.label) · \(summary)", #selector(selectMenuDevice(_:)))
            entry.representedObject = profile.id
            entry.state = profile.id == settings.selectedDevice ? .on : .off
            choices.addItem(entry)
        }
        if let device = activeDevice {
            choices.addItem(.separator())
            choices.addItem(item("重新配对这台…", #selector(runWizard)))
            choices.addItem(item("改名…", #selector(renameActiveDevice)))
            choices.addItem(item(device.profile.enabled ? "停用这台" : "启用这台", #selector(toggleMenuDevice)))
            choices.addItem(item("忘记这台…", #selector(forgetActiveDevice)))
        }
        choices.addItem(item("添加设备…", #selector(addDevice)))
        deviceMenuItem.title = "设备（\(settings.devices.count) 台）"
        deviceMenuItem.submenu = choices
    }

    @objc private func selectMenuDevice(_ sender: NSMenuItem) {
        if let id = sender.representedObject as? String { selectDevice(id) }
    }

    @objc private func toggleMenuDevice() { toggleActiveDevice() }

    @objc private func showPanel() {
        panel.toggle(relativeTo: statusItem.button)
    }

    @objc private func showDashboard() {
        panel.close()
        panel.model.onShowDashboard?()
    }

    /// 菜单栏右键进来的设置面板。先把功率面板收起来，免得两个浮窗叠在一起。
    @objc private func showSettings() {
        panel.close()
        SettingsController.shared.show(panelModel: panel.model, device: activeDevice, schedule: schedule)
    }

    @objc private func reconnect() {
        guard let s = activeDevice?.session else { return }
        Task { await s.reconnectNow() }
    }

    @objc private func toggleWatts() {
        do { try saveSettings { $0.showWattsInMenuBar.toggle() } }
        catch { presentAlert(title: "保存设置失败", text: error.localizedDescription); return }
        wattsItem.state = settings.showWattsInMenuBar ? .on : .off
        SettingsController.shared.model.showWattsInMenuBar = settings.showWattsInMenuBar
        // 图标模式和固定宽度是互斥的：切过去要重新按设置定宽度，再无条件重画一次。
        applyStatusItemLength()
        updateTitle(force: true)
    }

    /// 「菜单栏固定宽度」：勾上给菜单栏那一格钉死宽度，读数变化时整格不再伸缩。
    @objc private func toggleFixedMenuBarWidth() {
        do { try saveSettings { $0.fixedMenuBarWidth.toggle() } }
        catch { presentAlert(title: "保存设置失败", text: error.localizedDescription); return }
        fixedWidthItem.state = settings.fixedMenuBarWidth ? .on : .off
        SettingsController.shared.model.fixedMenuBarWidth = settings.fixedMenuBarWidth
        applyStatusItemLength()
        updateTitle(force: true)
        log.write("[tray] 菜单栏固定宽度 -> \(settings.fixedMenuBarWidth)")
    }

    /// 「面板始终在最前」：勾上把面板窗口层级提到 .floating，关掉回 .normal。
    /// 跟面板右上角那个图钉不是一回事 —— 图钉只管「点外面不收起」，这个是压别的窗口。
    @objc private func toggleAlwaysOnTop() {
        do { try saveSettings { $0.alwaysOnTop.toggle() } }
        catch { presentAlert(title: "保存设置失败", text: error.localizedDescription); return }
        alwaysOnTopItem.state = settings.alwaysOnTop ? .on : .off
        panel.setAlwaysOnTop(settings.alwaysOnTop)
        log.write("[panel] 始终在最前 -> \(settings.alwaysOnTop)")
    }

    /// 系统唤醒（合盖、睡眠、显示器断开）后重连一次。
    /// 60 秒内只做一次：屏幕反复亮灭会连着来好几条通知，不然就成重连风暴了。
    @objc private func didWake() {
        if let last = lastWakeReconnect, Date().timeIntervalSince(last) < 60 { return }
        lastWakeReconnect = Date()
        wakeReconnectTask?.cancel()
        schedule.suspend()
        log.write("[tray] 系统唤醒，重新建立连接")
        wakeReconnectTask = Task { @MainActor [weak self] in
            guard let self else { return }
            let reconnects = devices.values.compactMap { device in
                device.session.map { (device, $0) }
            }
            for (device, session) in reconnects {
                guard !Task.isCancelled, device.session === session else { continue }
                await session.reconnectNow()
                guard !Task.isCancelled else { return }
                let snapshot = await session.snapshot
                guard device.session === session else { continue }
                apply(snapshot, to: device)
            }
            guard !Task.isCancelled else { return }
            schedule.resume()
            wakeReconnectTask = nil
        }
    }

    @objc private func willSleep() {
        lastWakeReconnect = nil
        wakeReconnectTask?.cancel()
        wakeReconnectTask = nil
        schedule.suspend()
    }
    @objc private func timeZoneChanged() { schedule.timeZoneChanged() }
    @objc private func runWizard() { showWizard(for: activeDevice) }
    @objc private func addDevice() { showWizard(for: nil) }

    @objc private func openLog() {
        let url = AppSettings.logURL
        if !FileManager.default.fileExists(atPath: url.path) {
            FileManager.default.createFile(atPath: url.path, contents: Data())
        }
        NSWorkspace.shared.open(url)
    }

    @objc private func showConfig() {
        NSWorkspace.shared.activateFileViewerSelecting([AppSettings.fileURL])
    }

    // MARK: - 更新检查

    /// 菜单里「有新版」那行的小红点（9pt 实心圆）。放在菜单项的图标列里 ——
    /// 打红字在深色菜单里反而糊，一个实心点最好认。
    private static let updateDotImage: NSImage? = {
        let side: CGFloat = 9
        let img = NSImage(size: NSSize(width: side, height: side))
        img.lockFocus()
        NSColor.systemRed.setFill()
        NSBezierPath(ovalIn: NSRect(x: 0.5, y: 0.5, width: side - 1, height: side - 1)).fill()
        img.unlockFocus()
        img.isTemplate = false
        return img
    }()

    /// 把「有新版本」画到菜单那行：行首红点 + 标题里带版本号。没新版本就恢复原样，不留残影。
    private func refreshUpdateItem() {
        guard let it = checkUpdateItem else { return }
        if newVersion.isEmpty {
            it.title = "检查更新…"
            it.image = nil
        } else {
            it.title = "下载并安装更新（\(newVersion)）…"
            it.image = Self.updateDotImage
        }
    }

    @objc private func checkUpdates() {
        performUpdateCheck(automatically: false)
    }

    private func performUpdateCheck(automatically: Bool) {
        statusLineItem.title = "正在检查更新…"
        Task { @MainActor in
            UpdateCenter.shared.check(automatically: automatically)
        }
    }

    private func afterUpdateCheck(_ outcome: UpdateChecker.Outcome, automatically: Bool) {
        refreshMenuStatus()
        switch outcome {
        case .failed(let why):
            log.write("[update] 检查失败：\(why)")
            if !automatically { presentAlert(title: "没查成", text: why) }

        case .found(let rel):
            let newer = UpdateChecker.isNewer(rel.version, than: BuildInfo.version)
            log.write("[update] 线上 mac 最新 \(rel.version)，本机 \(BuildInfo.version)，"
                      + (newer ? "有新版本" : "已是最新"))
            panel.model.availableUpdate = newer ? rel : nil
            if !newer {
                if !newVersion.isEmpty {
                    newVersion = ""
                    refreshUpdateItem()
                    applyStatusItemLength()
                    updateTitle(force: true)
                }
                if !automatically {
                    presentAlert(title: "没有更新", text: "本机 \(BuildInfo.version)，CukControl 已发布的 macOS 包为 \(rel.version)。")
                }
                return
            }
            newVersion = rel.version
            refreshUpdateItem()
            applyStatusItemLength()
            updateTitle(force: true)
            if settings.notifyUpdates && notifiedUpdateVersion != rel.version {
                notifiedUpdateVersion = rel.version
                notifyUpdate(rel)
            }
            if !automatically {
                panel.close()
                SettingsController.shared.show(panelModel: panel.model, device: activeDevice,
                                               schedule: schedule, tab: .about, openUpdateNotice: true)
            }
        }
    }

    private func notifyUpdate(_ release: UpdateChecker.Release) {
        let content = UNMutableNotificationContent()
        content.title = "发现 CukControl 新版本 \(release.version)"
        content.body = "点击查看 GitHub 更新说明并一键安装（当前 \(BuildInfo.version)）"
        content.userInfo = ["kind": "app-update", "version": release.version]
        let request = UNNotificationRequest(identifier: "app-update-\(release.version)", content: content, trigger: nil)
        let targetKey = activeDevice?.profile.id ?? "app"
        UNUserNotificationCenter.current().add(request) { [log] error in
            if let error {
                log.write("[update-notify] \(error.localizedDescription)")
                DispatchQueue.main.async {
                    SettingsController.shared.model.notificationFailed(error, for: targetKey)
                }
            }
        }
    }

    private func offerUpdate(_ release: UpdateChecker.Release) {
        let a = NSAlert()
        a.messageText = "有新版本 \(release.version)"
        a.informativeText = "现在下载并安装，配对信息和采集记录会保留。"
        a.addButton(withTitle: "下载并安装")
        a.addButton(withTitle: "以后再说")
        NSApp.activate(ignoringOtherApps: true)
        if a.runModal() == .alertFirstButtonReturn {
            statusLineItem.title = "正在下载 CukControl 更新…"
            Task { @MainActor [weak self] in
                do {
                    try await CukControlUpdater.downloadAndInstall(release)
                    self?.log.write("[update] 已交接 \(release.version) 安装进程")
                } catch {
                    self?.log.write("[update] 安装失败：\(error.localizedDescription)")
                    self?.refreshMenuStatus()
                    self?.presentAlert(title: "更新失败", text: error.localizedDescription)
                }
            }
        }
    }

    private func presentAlert(title: String, text: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.addButton(withTitle: "知道了")
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    @objc private func toggleCheckUpdatesOnStart() {
        do {
            try saveSettings { $0.checkUpdatesOnStart.toggle() }
            checkUpdatesOnStartItem.state = settings.checkUpdatesOnStart ? .on : .off
            SettingsController.shared.model.checkUpdatesOnStart = settings.checkUpdatesOnStart
        } catch {
            presentAlert(title: "保存设置失败", text: error.localizedDescription)
        }
    }

    private func refreshLoginAtStartupItem() {
        loginAtStartupItem.isEnabled = Bundle.main.bundleURL.standardizedFileURL == CukControlInstaller.destination
        loginAtStartupItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
    }

    @objc private func toggleLoginAtStartup() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled { try service.unregister() }
            else { try service.register() }
            refreshLoginAtStartupItem()
            if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
        } catch {
            presentAlert(title: "登录启动设置失败", text: error.localizedDescription)
        }
    }

    @objc private func installApp() {
        let source = Bundle.main.bundleURL.standardizedFileURL
        if source == CukControlInstaller.destination {
            presentAlert(title: "CukControl 已安装", text: "应用位于 /Applications/CukControl.app。")
            return
        }
        if FileManager.default.fileExists(atPath: CukControlInstaller.destination.path) {
            let alert = NSAlert()
            alert.messageText = "替换已安装的 CukControl？"
            alert.informativeText = "新版本将替换 /Applications/CukControl.app，配置和采集记录会保留。"
            alert.addButton(withTitle: "替换")
            alert.addButton(withTitle: "取消")
            NSApp.activate(ignoringOtherApps: true)
            guard alert.runModal() == .alertFirstButtonReturn else { return }
        }
        do {
            try CukControlInstaller.copyCurrentApp()
            presentAlert(title: "安装完成", text: "CukControl 已安装到 /Applications/CukControl.app。请从“应用程序”打开新版本。")
            refreshLoginAtStartupItem()
            NSApp.terminate(nil)
        } catch {
            presentAlert(title: "安装失败", text: error.localizedDescription)
        }
    }

    @objc private func showAbout() {
        panel.close()
        SettingsController.shared.show(panelModel: panel.model, device: activeDevice, schedule: schedule, tab: .about)
    }

    func showStartupFlowIfNeeded() {
        if !settings.onboardingCompleted {
            showOnboarding()
        } else {
            showWizardIfNeeded()
        }
    }

    @objc func showOnboarding() {
        panel.close()
        Task { @MainActor [weak self] in
            guard let self else { return }
            OnboardingController.shared.show(
                model: self.panel.model,
                onPair: { [weak self] in self?.runWizard() },
                onOpenDashboard: { [weak self] in self?.showDashboard() },
                onOpenSettings: { [weak self] in self?.showSettings() },
                onFinish: { [weak self] in
                    guard let self, !self.settings.onboardingCompleted else { return }
                    try? self.saveSettings { $0.onboardingCompleted = true }
                    self.log.write("[onboarding] 已完成")
                }
            )
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    // MARK: - 面板动作

    private func wirePanel() {
        panel.model.onPair = { [weak self] in self?.runWizard() }
        panel.model.onAddDevice = { [weak self] in self?.addDevice() }
        panel.model.onSelectDevice = { [weak self] in self?.selectDevice($0) }
        panel.model.onToggleDevice = { [weak self] in self?.toggleActiveDevice() }
        panel.model.onRenameDevice = { [weak self] in self?.renameActiveDevice() }
        panel.model.onForgetDevice = { [weak self] in self?.forgetActiveDevice() }
        panel.model.onReconnect = { [weak self] in self?.reconnect() }
        panel.model.onQuit = { NSApp.terminate(nil) }
        panel.model.onSetPort = { [weak self] index, on in self?.setPort(index, on) }
        panel.model.onSetScene = { [weak self] mode in self?.setScene(mode) }
        panel.model.pollInterval = settings.pollInterval
        panel.model.chartSeconds = settings.chartSeconds
        panel.model.classicDeviceView = settings.classicDeviceView
        panel.model.captureReportOrder = settings.captureReportOrder
        panel.model.onCaptureReportOrderChanged = { [weak self] order in
            guard let self else { return }
            do {
                try self.saveSettings { $0.captureReportOrder = order }
            } catch {
                self.panel.model.captureReportOrder = self.settings.captureReportOrder
                self.panel.model.error = "保存报告排列失败：\(error.localizedDescription)"
            }
        }
        panel.model.onDevicePresentationChanged = { [weak self] classic in
            guard let self else { return }
            do {
                try self.saveSettings { $0.classicDeviceView = classic }
            } catch {
                self.panel.model.classicDeviceView = self.settings.classicDeviceView
                self.panel.model.error = "保存展示设置失败：\(error.localizedDescription)"
            }
        }

        // 曲线页右上角的时长胶囊，点击后循环切换四档。
        panel.model.onChartSecondsChanged = { [weak self] sec in
            guard let self else { return }
            do {
                try self.saveSettings { $0.chartSeconds = sec }
            } catch {
                self.panel.model.chartSeconds = self.settings.chartSeconds
                self.log.write("[panel] 保存曲线时长失败：\(error)")
                return
            }
            self.log.write("[panel] 曲线时长 -> \(sec)s")
        }

        // 面板底部「关于」：切到设置的关于页。
        panel.model.onShowAbout = { [weak self] in
            guard let self else { return }
            self.panel.close()
            SettingsController.shared.show(panelModel: self.panel.model, device: self.activeDevice,
                                           schedule: self.schedule, tab: .about)
        }

        panel.model.onShowUpdateNotice = { [weak self] in
            guard let self else { return }
            self.panel.close()
            SettingsController.shared.show(panelModel: self.panel.model, device: self.activeDevice,
                                           schedule: self.schedule, tab: .about, openUpdateNotice: true)
        }

        panel.model.onShowSettings = { [weak self] in self?.showSettings() }

        panel.model.onPollIntervalChanged = { [weak self] v in
            guard let self else { return }
            do {
                try self.saveSettings { $0.pollInterval = v }
            } catch {
                self.panel.model.pollInterval = self.settings.pollInterval
                self.log.write("[panel] 保存轮询间隔失败：\(error)")
                return
            }
            self.log.write("[panel] 轮询间隔 -> \(v)s")
            for device in self.devices.values {
                if let s = device.session { Task { await s.setPollInterval(v) } }
            }
        }

        panel.model.onStartCapture = { [weak self] port in self?.startCapture(port) }
        panel.model.onStopCapture = { [weak self] in
            guard let s = self?.activeDevice?.session else { return }
            Task { await s.stopCapture() }
        }
    }

}
#endif
