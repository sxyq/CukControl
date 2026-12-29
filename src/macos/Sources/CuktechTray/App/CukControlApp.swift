import AppKit
import SwiftUI
import CuktechCore

// 当前 Command Line Tools 缺少 SwiftUIMacros，直接使用系统的状态属性包装器。
typealias ViewState<Value> = SwiftUI.State<Value>

final class LaunchState: ObservableObject {
    @Published var controller: TrayController?
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let launch = LaunchState()
    private static let diagnosticLog = LogFile(url: AppSettings.logURL)
    private var dashboardWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let icon = NSImage(contentsOf: iconURL) {
            NSApp.applicationIconImage = icon
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        var settings: AppSettings
        do {
            settings = try AppSettings.load()
        } catch {
            let alert = NSAlert()
            alert.messageText = "CukControl 配置无法读取"
            alert.informativeText = "\(AppSettings.fileURL.path)\n\(error.localizedDescription)\n原配置保持不变。"
            alert.runModal()
            NSApp.terminate(nil)
            return
        }
        guard acceptPrivacy(&settings) else {
            NSApp.terminate(nil)
            return
        }
        let controller = TrayController(settings: settings)
        controller.start()
        launch.controller = controller
        controller.panel.model.onShowDashboard = { [weak self] in self?.showDashboardWindow() }
        controller.showStartupFlowIfNeeded()
    }

    func showDashboardWindow() {
        guard let controller = launch.controller else { return }
        let model = controller.panel.model
        if let window = dashboardWindow {
            Self.diagnosticLog.write("[dashboard-window] event=reuse windowNumber=\(window.windowNumber) bleConnected=\(model.snapshot.connected)")
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        model.refreshSnapshot()
        let content = DashboardView(model: model, discovery: WizardController.shared.model)
            .background(MonitorWindowLifetime { [weak model] visible in
                guard let model, model.monitorVisible != visible else { return }
                model.monitorVisible = visible
                if visible { model.refreshSnapshot() }
            })
        let window = NSWindow(contentViewController: NSHostingController(rootView: AnyView(content)))
        window.title = BuildInfo.appName
        window.titleVisibility = .hidden
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.toolbarStyle = .unifiedCompact
        window.minSize = NSSize(width: 620, height: 0)
        window.setContentSize(NSSize(width: 1180, height: 820))
        window.isReleasedWhenClosed = false
        window.delegate = self
        dashboardWindow = window
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        Self.diagnosticLog.write("[dashboard-window] event=create windowNumber=\(window.windowNumber) bleConnected=\(model.snapshot.connected)")
    }

    func windowWillClose(_ notification: Notification) {
        guard let window = notification.object as? NSWindow, window === dashboardWindow else { return }
        window.delegate = nil
        if let view = launch.controller?.panel.model.chargerMetalView, view.window === window {
            view.tearDown()
        }
        // 在宿主脱离窗口前移除 SwiftUI 子树，让辅助功能节点释放关联的 AppKit 视图。
        if let host = window.contentViewController as? NSHostingController<AnyView> {
            host.rootView = AnyView(EmptyView())
            host.view.layoutSubtreeIfNeeded()
        }
        dashboardWindow = nil
        Self.diagnosticLog.write("[dashboard-window] event=close windowNumber=\(window.windowNumber) bleConnected=\(launch.controller?.panel.model.snapshot.connected ?? false)")
        DispatchQueue.main.async { [weak window] in
            window?.contentViewController = nil
        }
        if let model = launch.controller?.panel.model, model.monitorVisible { model.monitorVisible = false }
    }

    private func acceptPrivacy(_ settings: inout AppSettings) -> Bool {
        guard !settings.privacyAccepted else { return true }
        let alert = NSAlert()
        alert.messageText = "CukControl 隐私说明"
        alert.informativeText = """
        扫码配对时，CukControl 访问小米云取得二维码与设备凭据。账号、密码和登录确认在手机米家中完成。

        配置、登录会话、日志和采集报告保存在本机的 ~/Library/Application Support/CuktechTray/。读数与控制通过蓝牙传输，不上传采集数据。主动查找更新时只读取 CukControl 的公开发布列表。

        同意后才会扫描和连接蓝牙、启动本机定时。
        """
        alert.addButton(withTitle: "同意并继续")
        alert.addButton(withTitle: "不同意，退出")
        guard alert.runModal() == .alertFirstButtonReturn else { return false }
        do {
            settings.privacyAccepted = true
            try settings.save()
            return true
        } catch {
            NSAlert(error: error).runModal()
            return false
        }
    }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let controller = launch.controller else { return .terminateNow }
        Task { @MainActor in
            await controller.shutdown()
            NSApp.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showDashboardWindow()
        return true
    }
}

@main
struct CukControlApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    init() {
        if CommandLine.arguments.count == 7, CommandLine.arguments[1] == "--apply-update" {
            do {
                if let warning = try CukControlUpdater.applyStagedUpdate(Array(CommandLine.arguments.dropFirst(2))) {
                    let alert = NSAlert()
                    alert.messageText = "CukControl 更新已启动"
                    alert.informativeText = warning
                    alert.addButton(withTitle: "知道了")
                    alert.runModal()
                }
                exit(0)
            } catch {
                NSAlert(error: error).runModal()
                exit(1)
            }
        }
        if CommandLine.arguments.contains("--version") { print(BuildInfo.version); exit(0) }
        if CommandLine.arguments.contains("--selftest") {
            let bundle = Bundle.main
            let valid = bundle.bundleIdentifier != nil
                && bundle.infoDictionary?["CFBundleShortVersionString"] as? String == BuildInfo.version
                && bundle.url(forResource: "AppIcon", withExtension: "icns") != nil
                && bundle.url(forResource: "UltraTree-device", withExtension: "png") != nil
            print(valid ? "[selftest] app bundle ok" : "[selftest] app bundle invalid")
            exit(valid ? 0 : 1)
        }
    }
    var body: some Scene {
        // AppKit owns the dashboard. Keep SwiftUI only for menu commands.
        Settings { EmptyView() }
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("关于 \(BuildInfo.appName)") {
                    if delegate.launch.controller != nil { AboutController.shared.show() }
                }
            }
            CommandGroup(replacing: .newItem) {
                Button("显示监测窗口") { delegate.showDashboardWindow() }
                    .keyboardShortcut("1", modifiers: .command)
            }
            CommandGroup(replacing: .appSettings) {
                Button("设备设置…") { delegate.launch.controller?.panel.model.onShowSettings?() }
                    .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}

private struct MonitorWindowLifetime: NSViewRepresentable {
    let onVisibilityChange: (Bool) -> Void

    func makeNSView(context: Context) -> MonitorWindowObserver {
        let view = MonitorWindowObserver()
        view.onVisibilityChange = onVisibilityChange
        return view
    }

    func updateNSView(_ view: MonitorWindowObserver, context: Context) {
        view.onVisibilityChange = onVisibilityChange
    }

    static func dismantleNSView(_ view: MonitorWindowObserver, coordinator: ()) { view.detach() }
}

private final class MonitorWindowObserver: NSView {
    var onVisibilityChange: ((Bool) -> Void)?
    private var observers: [NSObjectProtocol] = []

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        removeObservers()
        guard let window else { return }
        for name in [NSWindow.didChangeOcclusionStateNotification,
                     NSWindow.didMiniaturizeNotification, NSWindow.didDeminiaturizeNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) {
                [weak self] _ in self?.updateVisibility()
            })
        }
        for name in [NSApplication.didHideNotification, NSApplication.didUnhideNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) {
                [weak self] _ in self?.updateVisibility()
            })
        }
        updateVisibility()
    }

    private func updateVisibility() {
        guard let window else { return }
        let visible = !NSApp.isHidden && window.isVisible && !window.isMiniaturized &&
            window.occlusionState.contains(.visible)
        onVisibilityChange?(visible)
    }

    func detach() {
        removeObservers()
        onVisibilityChange = nil
    }

    private func removeObservers() {
        observers.forEach(NotificationCenter.default.removeObserver)
        observers.removeAll()
    }

    deinit { detach() }
}
