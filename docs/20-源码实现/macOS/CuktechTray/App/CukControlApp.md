# CukControlApp.swift

源码：<code>src/macos/Sources/CuktechTray/App/CukControlApp.swift</code>；源码版本 <code>5ce95d67116dd8ab943c62da124c6caaa9387a89</code>；160 行。10 个普通实现体、9 个闭包体。需求 R-01、R-15、R-17；helper 更新入口属 R-14。
；CSV 实现体 19 条。

## 类型与属性

| 类型/属性 | 状态和数据流 |
|---|---|
| ViewState<Value> | SwiftUI.State<Value> 的系统别名。 |
| LaunchState.controller | @Published TrayController?；AppDelegate 强持有启动状态，LaunchDashboard 观察它。 |
| AppDelegate.launch | LaunchState；NSApplicationDelegateAdaptor 生命周期。 |
| CukControlApp.delegate | 私有 NSApplicationDelegateAdaptor；SwiftUI App 根入口。 |
| LaunchDashboard.launch | 启动状态；controller 未建立时 body 不展示 Dashboard。 |
| MonitorWindowSizing.WindowView | 无字段；view 入窗时设 contentMinSize。 |

## 普通实现体

<a id="sym-cukcontrolapp-appdelegate-applicationdidfinishlaunching-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#AppDelegate.applicationDidFinishLaunching(_:)#method#func applicationDidFinishLaunching(_ notification: Notification)

完整签名：func applicationDidFinishLaunching(_ notification: Notification)。起止行：L15–L41；访问级别：internal。
功能与设计目的：加载本机配置并建立应用主控制器。
输入参数：启动 Notification；不读取。
返回值与错误：Void；配置读取失败会提示并终止启动。
实现流程：加载 icns、设 regular activation 并激活；AppSettings.load；acceptPrivacy；创建 TrayController；start；保存到 launch.controller；showWizardIfNeeded。
调用关系：框架调用 NSApplicationDelegate；直接被调 AppSettings.load、AppDelegate.acceptPrivacy、TrayController.init/start/showWizardIfNeeded。
状态与副作用：设置应用图标、访问 config.json、可能启动蓝牙与定时规则。
并发及生命周期：AppKit 启动回调；同步 modal alert。
边界条件：配置异常或隐私未接受即 NSApp.terminate。
算法及性能：O(配置大小+设备数)。
需求及验证证据：R-01；无 Tray 启动测试；SmokeTests.testBuildInfo 不覆盖此流程；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-appdelegate-acceptprivacy-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#AppDelegate.acceptPrivacy(_:)#method#private func acceptPrivacy(_ settings: inout AppSettings) -> Bool

完整签名：private func acceptPrivacy(_ settings: inout AppSettings) -> Bool。起止行：L43–L65；访问级别：private。
功能与设计目的：首次启动要求同意隐私说明并保存选择。
输入参数：可变 AppSettings。
返回值与错误：Bool 表示是否继续；存储错误显示 NSAlert 并返回 false。
实现流程：已同意则 true；否则显示两按钮 alert；拒绝 false；同意后改 privacyAccepted 并调用 save。
调用关系：直接调用者 applicationDidFinishLaunching；被调 AppSettings.save、NSAlert.runModal。
状态与副作用：仅同意后写 config.json。
并发及生命周期：主线程同步等待用户。
边界条件：取消/拒绝均不保存。
算法及性能：O(1) 字段操作加一次 JSON 写入。
需求及验证证据：R-15；无直接测试；未验证：本轮未执行测试或构建。提示文字称会话保存在应用数据目录，当前配对调用链未找到 session save/load 调用，实际会话文件未知。

<a id="sym-cukcontrolapp-appdelegate-applicationshouldterminate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#AppDelegate.applicationShouldTerminate(_:)#method#func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply

完整签名：func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply。起止行：L66–L73；访问级别：internal。
功能与设计目的：退出前完成 Tray 异步清理。
输入参数：NSApplication sender，不读取。
返回值与错误：无 controller 返回 terminateNow；有 controller 返回 terminateLater。
实现流程：MainActor Task await TrayController.shutdown；再向 NSApp.reply(toApplicationShouldTerminate: true)。
调用关系：框架调用；直接被调 TrayController.shutdown。
状态与副作用：关闭观察者、蓝牙会话、定时器并刷新本机写入。
并发及生命周期：退出期间 MainActor 异步任务；AppKit 暂缓终止。
边界条件：controller 未建立则立即允许退出。
算法及性能：退出等待时间由 shutdown 的活动任务决定。
需求及验证证据：R-01/R-11；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-appdelegate-applicationshouldhandlereopen-hasvisiblewindows-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#AppDelegate.applicationShouldHandleReopen(_:hasVisibleWindows:)#method#func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool

完整签名：func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool。起止行：L74–L77；访问级别：internal。
功能与设计目的：用户从 Dock 重开时请求显示监测窗口。
输入参数：sender、可见窗口标记；均不读取。
返回值与错误：恒 true；无错误。
实现流程：调用可选 onShowDashboard。
调用关系：框架动态调用；直接被调 PanelModel.onShowDashboard 闭包。
状态与副作用：可能展示 monitor window。
并发及生命周期：同步 AppKit 回调。
边界条件：无 controller 或 callback 时无动作。
算法及性能：O(1)。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-init-initializer-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.init()#initializer#init()

完整签名：init()。起止行：L83–L109；访问级别：internal。
功能与设计目的：处理更新 helper、版本与 bundle 自测命令行模式。
输入参数：无显式参数。
返回值与错误：无返回；helper 错误弹 alert 后 exit(1)。
实现流程：仅 7 个参数且第 1 个是 --apply-update 时调用 applyStagedUpdate，显示可选提示后 exit(0)；含 --version 时打印 BuildInfo.version 后退出；含 --selftest 时核对 bundle id/version/icon/设备 PNG 后按结果退出；否则进入普通 SwiftUI 生命周期。
调用关系：SwiftUI App 创建阶段动态调用；helper 由 CukControlUpdater.stageAndLaunch 启动；被调 CukControlUpdater.applyStagedUpdate。
状态与副作用：CLI 模式可退出进程；selftest 只读取 bundle 资源。
并发及生命周期：App 初始化同步执行。
边界条件：apply-update 参数数不符时不进入该分支。
算法及性能：资源存在性查询 O(1)；helper 路径切换见 updater 文档。
需求及验证证据：R-14/R-17；SmokeTests.testBuildInfo 仅测试版本值；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body#getter#var body: some Scene { get }

完整签名：var body: some Scene { get }。起止行：L110–L137；访问级别：internal。
功能与设计目的：声明 monitor window、大小与应用菜单命令。
输入参数：delegate adaptor 状态。
返回值与错误：SwiftUI Scene；无错误。
实现流程：建 monitor Window 与 LaunchDashboard；设最小/默认尺寸、启动展示与 resizability；替换关于、显示监测窗口、设备设置命令。
调用关系：SwiftUI 动态求值；直接关联 LaunchDashboard.body、AboutController.show、PanelModel.onShowDashboard、PanelModel.onShowSettings。
状态与副作用：按钮点击才触发相应窗口动作。
并发及生命周期：SwiftUI scene 生命周期；窗口由系统持有。
边界条件：controller 未建立时可选回调不执行。
算法及性能：常量数量的 scene 与命令声明。
需求及验证证据：R-01/R-14/R-17；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-launchdashboard-body-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#LaunchDashboard.body#getter#var body: some View { get }

完整签名：var body: some View { get }。起止行：L143–L147；访问级别：internal。
功能与设计目的：controller 建立后展示主 Dashboard。
输入参数：LaunchState。
返回值与错误：DashboardView 或空 View；无错误。
实现流程：读取 controller；传 panel.model 与 WizardController.shared.model。
调用关系：SwiftUI monitor window 动态求值；直接被调 DashboardView.init。
状态与副作用：只读发布状态。
并发及生命周期：LaunchState 的 @Published 变化触发 SwiftUI 重算。
边界条件：controller 为 nil 时不展示主视图。
算法及性能：O(1)。
需求及验证证据：R-01/R-02/R-05；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-monitorwindowsizing-windowview-viewdidmovetowindow-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#MonitorWindowSizing.WindowView.viewDidMoveToWindow()#method#override func viewDidMoveToWindow()

完整签名：override func viewDidMoveToWindow()。起止行：L153–L156；访问级别：internal。
功能与设计目的：为 monitor NSWindow 设最小内容尺寸。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：调用 super；将 window.contentMinSize 设为 620×0。
调用关系：AppKit NSView 生命周期动态调用；被调 NSView.super.viewDidMoveToWindow。
状态与副作用：写系统窗口尺寸约束。
并发及生命周期：view 移入窗口时发生。
边界条件：window 为 nil 时不写入。
算法及性能：O(1)。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-monitorwindowsizing-makensview-context-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#MonitorWindowSizing.makeNSView(context:)#method#func makeNSView(context: Context) -> WindowView

完整签名：func makeNSView(context: Context) -> WindowView。起止行：L158–L158；访问级别：internal。
功能与设计目的：创建尺寸适配 NSView。
输入参数：SwiftUI Context，不读取。
返回值与错误：新 WindowView；无错误。
实现流程：构造并返回。
调用关系：SwiftUI NSViewRepresentable 动态调用。
状态与副作用：创建一个 NSView。
并发及生命周期：由 SwiftUI 管理。
边界条件：无。
算法及性能：O(1)。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-monitorwindowsizing-updatensview-context-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#MonitorWindowSizing.updateNSView(_:context:)#method#func updateNSView(_ view: WindowView, context: Context)

完整签名：func updateNSView(_ view: WindowView, context: Context)。起止行：L159–L159；访问级别：internal。
功能与设计目的：满足 NSViewRepresentable 更新入口。
输入参数：既有 view 与 Context；均不使用。
返回值与错误：Void；无错误。
实现流程：空实现。
调用关系：SwiftUI NSViewRepresentable 动态调用。
状态与副作用：无。
并发及生命周期：SwiftUI 更新视图时调用。
边界条件：当前没有更新需求。
算法及性能：O(1)。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

## 闭包实现体

闭包访问级别随父条目；UI builder 不改持久化状态。闭包中跨类型被调者均写稳定 Symbol_ID。

<a id="sym-cukcontrolapp-appdelegate-applicationshouldterminate-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#AppDelegate.applicationShouldTerminate(_:).closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L68–L71；访问级别：词法闭包。
父实现体：AppDelegate.applicationShouldTerminate；语法位置 L68–71 MainActor Task；触发条件：有 controller 的退出请求；捕获：controller；输入输出：无/Void；状态变化：await 清理并回复 NSApp。
功能与设计目的：完成退出前清理。输入参数：无。返回值与错误：Void。实现流程：await controller.shutdown；reply true。调用关系：由委托方法创建；调用 TrayController.shutdown。状态与副作用：关闭设备与日志资源。并发及生命周期：MainActor task；边界条件：task 完成前系统保持 terminateLater。算法及性能：由 shutdown 决定。需求及验证证据：R-01/R-11；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-window-buildinfo-appname-id-monitor-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@window-buildinfo-appname-id-monitor#closure#closure()#callsite#Window(BuildInfo.appName, id: "monitor")
完整签名：closure()。起止行：L111–L116；访问级别：词法闭包。
父实现体：CukControlApp.body；语法位置 L111–119 Window content；触发：SwiftUI 建立 Scene；捕获：delegate.launch；输入输出：无/LaunchDashboard View；状态变化：无。
功能与设计目的：构造监测窗口根视图。输入参数：无。返回值与错误：View。实现流程：创建 LaunchDashboard、最小宽度、尺寸 view 与透明背景。调用关系：SwiftUI Window builder；调用 LaunchDashboard.init 与 MonitorWindowSizing。状态与副作用：无业务副作用。并发及生命周期：系统窗口创建时调用。边界条件：controller 未就绪时 dashboard 空置。算法及性能：O(1)。需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands#closure#closure()#callsite#.commands
完整签名：closure()。起止行：L122–L136；访问级别：词法闭包。
父实现体：CukControlApp.body；语法位置 L122–136 commands；触发：SwiftUI 读取命令声明；捕获 delegate；输入输出：无/Void；状态变化：注册菜单。
功能与设计目的：定义替换的三个菜单命令组。输入参数：无。返回值与错误：Void。实现流程：组装 appInfo/newItem/appSettings。调用关系：SwiftUI CommandMenu builder；内部再建 3 个 group 闭包。状态与副作用：注册命令。并发及生命周期：Scene 构建期。边界条件：回调检查 controller。算法及性能：固定 3 组。需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appinfo-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands.closure@commandgroup-replacing-appinfo#closure#closure()#callsite#CommandGroup(replacing: .appInfo)
完整签名：closure()。起止行：L123–L127；访问级别：词法闭包。
父实现体：CukControlApp.body；L123–126；CommandGroup replacing appInfo。触发：菜单声明；捕获 BuildInfo.appName/delegate；输入输出：无/Void；状态变化：添加关于命令。
功能与设计目的：替换 App Info 命令项。输入参数：无。返回值与错误：Void。实现流程：声明 About 按钮。调用关系：SwiftUI CommandGroup；含关于按钮 action。状态与副作用：菜单配置。并发及生命周期：菜单构建时。边界条件：无。算法及性能：O(1)。需求及验证证据：R-01/R-14；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appinfo-closure-button-buildinfo-appname-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands.closure@commandgroup-replacing-appinfo.closure@button-buildinfo-appname#closure#closure()#callsite#Button("关于 \(BuildInfo.appName)") {
完整签名：closure()。起止行：L124–L126；访问级别：词法闭包。
父实现体：CukControlApp.body；L124–126；Button action。触发：点击关于；捕获 delegate；输入输出：无/Void；状态变化：可能创建/显示 About 窗口。
功能与设计目的：显示 About。输入参数：无。返回值与错误：Void。实现流程：controller 非 nil 时调用 show。调用关系：Button 动作；调用 AboutController.show。状态与副作用：开窗。并发及生命周期：主线程交互。边界条件：controller nil 时无动作。算法及性能：O(1)。需求及验证证据：R-01/R-14；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-newitem-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands.closure@commandgroup-replacing-newitem#closure#closure()#callsite#CommandGroup(replacing: .newItem)
完整签名：closure()。起止行：L128–L131；访问级别：词法闭包。
父实现体：CukControlApp.body；L128–130；CommandGroup replacing newItem。触发：构建命令菜单；捕获 delegate；输入输出：无/Void；状态变化：添加显示窗口命令。
功能与设计目的：替换新建项目菜单组。输入参数：无。返回值与错误：Void。实现流程：声明 dashboard 按钮与快捷键。调用关系：SwiftUI CommandGroup；含 dashboard action。状态与副作用：菜单配置。并发及生命周期：Scene 构建期。边界条件：无。算法及性能：O(1)。需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-newitem-closure-button-delegate-l-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands.closure@commandgroup-replacing-newitem.closure@button-delegate-l#closure#closure()#callsite#Button("显示监测窗口") { delegate.l
完整签名：closure()。起止行：L129–L129；访问级别：词法闭包。
父实现体：CukControlApp.body；L129–130；Button action。触发：点击或 ⌘1；捕获 delegate；输入输出：无/Void；状态变化：调用 Dashboard 显示回调。
功能与设计目的：恢复监测窗口。输入参数：无。返回值与错误：Void。实现流程：optional 调用 onShowDashboard。调用关系：Button；调用 PanelModel.onShowDashboard。状态与副作用：显示窗口。并发及生命周期：主线程动作。边界条件：controller nil 时无动作。算法及性能：O(1)。需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appsettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands.closure@commandgroup-replacing-appsettings#closure#closure()#callsite#CommandGroup(replacing: .appSettings)
完整签名：closure()。起止行：L132–L135；访问级别：词法闭包。
父实现体：CukControlApp.body；L132–134；CommandGroup replacing appSettings。触发：构建菜单；捕获 delegate；输入输出：无/Void；状态变化：添加设备设置命令。
功能与设计目的：替换 App Settings 菜单组。输入参数：无。返回值与错误：Void。实现流程：声明设置按钮与快捷键。调用关系：SwiftUI CommandGroup；含 settings action。状态与副作用：菜单配置。并发及生命周期：Scene 构建期。边界条件：无。算法及性能：O(1)。需求及验证证据：R-01/R-08；未验证：本轮未执行测试或构建。

<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-commands-closure-commandgroup-replacing-appsettings-closure-button-delegate-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/CukControlApp.swift#CukControlApp.body.closure@commands.closure@commandgroup-replacing-appsettings.closure@button-delegate#closure#closure()#callsite#Button("设备设置…") { delegate
完整签名：closure()。起止行：L133–L133；访问级别：词法闭包。
父实现体：CukControlApp.body；L133–134；Button action。触发：点击或 ⌘,；捕获 delegate；输入输出：无/Void；状态变化：触发可选设置 callback。
功能与设计目的：显示设备设置。输入参数：无。返回值与错误：Void。实现流程：optional 调用 PanelModel.onShowSettings。
调用关系：Button；调用 PanelModel.onShowSettings→TrayController.showSettings。状态与副作用：开设置窗口。
并发及生命周期：主线程动作。边界条件：callback 缺失时无动作。算法及性能：O(1)。需求及验证证据：R-01/R-08；未验证：本轮未执行测试或构建。

