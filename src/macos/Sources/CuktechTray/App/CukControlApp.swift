import AppKit
import SwiftUI
import CuktechCore

// 当前 Command Line Tools 缺少 SwiftUIMacros，直接使用系统的状态属性包装器。
typealias ViewState<Value> = SwiftUI.State<Value>

final class LaunchState: ObservableObject {
    @Published var controller: TrayController?
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let launch = LaunchState()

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
        controller.showWizardIfNeeded()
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
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        launch.controller?.panel.model.onShowDashboard?()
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
        Window(BuildInfo.appName, id: "monitor") {
            LaunchDashboard(launch: delegate.launch)
                .frame(minWidth: 620, minHeight: 0)
                .background(MonitorWindowSizing().allowsHitTesting(false))
                .containerBackground(.clear, for: .window)
        }
        .defaultLaunchBehavior(.presented)
        .defaultSize(width: 1180, height: 820)
        .windowStyle(.automatic)
        .windowResizability(.contentMinSize)
        .windowToolbarStyle(.unifiedCompact)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("关于 \(BuildInfo.appName)") {
                    if delegate.launch.controller != nil { AboutController.shared.show() }
                }
            }
            CommandGroup(replacing: .newItem) {
                Button("显示监测窗口") { delegate.launch.controller?.panel.model.onShowDashboard?() }
                    .keyboardShortcut("1", modifiers: .command)
            }
            CommandGroup(replacing: .appSettings) {
                Button("设备设置…") { delegate.launch.controller?.panel.model.onShowSettings?() }
                    .keyboardShortcut(",", modifiers: .command)
            }
        }
    }
}

private struct LaunchDashboard: View {
    @ObservedObject var launch: LaunchState

    var body: some View {
        if let controller = launch.controller {
            DashboardView(model: controller.panel.model, discovery: WizardController.shared.model)
        }
    }
}

/// SwiftUI 的可读宽度与实际 NSWindow 使用同一尺寸约束；高度交给内容滚动。
private struct MonitorWindowSizing: NSViewRepresentable {
    final class WindowView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            window?.contentMinSize = NSSize(width: 620, height: 0)
        }
    }
    func makeNSView(context: Context) -> WindowView { WindowView() }
    func updateNSView(_ view: WindowView, context: Context) {}
}
