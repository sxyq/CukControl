# TrayController.swift

源码：<code>src/macos/Sources/CuktechTray/App/TrayController.swift</code>；源码版本 <code>5ce95d67116dd8ab943c62da124c6caaa9387a89</code>；696 行。CSV 中 93 个实现体：43 个普通实现体、50 个闭包。涉及 R-01 至 R-15。

## 类型与属性

| 属性 | 当前状态、写入者与读取者 |
|---|---|
| settings | 启动配置；saveSettings 成功后替换；菜单、设备与定时流程读取。 |
| log | LogFile(AppSettings.logURL)；启动、BLE、更新与设置流程写入。 |
| statusItem/statusMenu | NSStatusItem 与右键菜单；controller 生命周期内保留。 |
| panel | PanelController；onShow/设备/采集回调指向本 controller。 |
| devices | profile id→TrayDevice 字典；loadDevices、配对、忘记设备更新。 |
| schedule | 由 settings.clockRules 建立；resume/suspend 与连接态联动。 |
| snapshot | 私有计算属性，读 activeDevice.snapshot，缺设备用空 DeviceSnapshot。 |
| statusLineItem/deviceMenuItem/wattsItem/alwaysOnTopItem/fixedWidthItem | 菜单构造时赋值，后续由状态与设置动作改标题/勾选。 |
| lastRenderedTitleKey | 菜单栏绘制内容键；变化才写 attributedTitle。 |
| lastWakeReconnect/wakeReconnectTask | 记录唤醒节流与顺序重连任务；睡眠/退出时取消。 |
| checkUpdateItem/checkUpdatesOnStartItem/loginAtStartupItem | 菜单项；buildMenu 创建，动作后刷新状态。 |
| newVersion/checkingUpdate | 当前提示版本与请求互斥标记；查询结果更新。 |
| scheduleFeedbackID | 延时恢复菜单状态的 UUID，淘汰旧延时回调。 |
| powerIcon/updateDotImage/fixedMenuBarLength | 静态模板图、红点图与 58 点固定宽度；图像 closure 见闭包条目。 |

## 普通实现体

<a id="sym-traycontroller-traycontroller-snapshot-getter-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.snapshot#getter#private var snapshot: DeviceSnapshot { get }
完整签名：private var snapshot: DeviceSnapshot { get }。起止行：L18–L18；访问级别：private。
功能与设计目的：提供当前活动设备快照。输入参数：无。返回值与错误：active snapshot 或新空快照；无错误。实现流程：读取 activeDevice.snapshot。调用关系：TrayController 内部读者；读取 Devices.TrayController.activeDevice。状态与副作用：无。并发及生命周期：同步。边界条件：无活动设备时返回空值模型。算法及性能：O(1)。需求及验证证据：R-05；无 Tray 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-init-settings-initializer-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init(settings:)#initializer#init(settings: AppSettings)
完整签名：init(settings: AppSettings)。起止行：L45–L61；访问级别：internal。
功能与设计目的：构造菜单栏控制器并接通子系统。
输入参数：已载入 AppSettings。
返回值与错误：TrayController；不抛错。
实现流程：保存 settings；创建 ClockSchedule、LogFile、NSStatusItem；super.init；建菜单；绑定 schedule feedback、status button、panel；恢复置顶、设置日志回调、宽度和标题。
调用关系：直接调用者 AppDelegate.applicationDidFinishLaunching；被调 buildMenu、wireStatusItemButton、wirePanel、panel.setAlwaysOnTop、applyStatusItemLength、updateTitle。
状态与副作用：创建菜单栏 item、controller 持有菜单/面板/日志。
并发及生命周期：由启动委托主线程创建；闭包弱捕获 self。
边界条件：statusItem.button 缺失时 wireStatusItemButton 返回。
算法及性能：固定菜单项 O(1)。
需求及验证证据：R-01/R-14；无 Tray 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-start-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()
完整签名：func start()。起止行：L65–L98；访问级别：internal。
功能与设计目的：启动采集归档、设备、Mac 定时和系统观察。
输入参数：无。
返回值与错误：Void；错误通过日志/模型状态传递。
实现流程：loadCaptures、写启动日志、loadDevices；连接 schedule.save 与 connectedSession；resume；注册唤醒/睡眠/时区/呈现通知；设置开启时 8 秒后自动查更新。
调用关系：直接调用者 AppDelegate.applicationDidFinishLaunching；被调 PanelModel.loadCaptures、loadDevices、ClockSchedule.resume、performUpdateCheck。
状态与副作用：注册 NotificationCenter 观察者；启动 BLE 与 timer；创建延迟更新闭包。
并发及生命周期：系统通知由 controller 选择器处理；shutdown 移除观察者。
边界条件：自动更新受 checkUpdatesOnStart 控制。
算法及性能：设备启动 O(设备数)。
需求及验证证据：R-01；无 Tray 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-shutdown-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.shutdown()#method#@MainActor func shutdown() async
完整签名：@MainActor func shutdown() async。起止行：L100–L112；访问级别：internal。
功能与设计目的：退出前停止外部事件与设备任务。
输入参数：无。
返回值与错误：Void；不抛错。
实现流程：移除两类通知观察；关闭 wizard；取消唤醒 task；suspend schedule；stop 所有设备；await retiring；flush capture writes；写并 flush 退出日志。
调用关系：直接调用者 AppDelegate.applicationShouldTerminate；被调 WizardController.closeAll、ClockSchedule.suspend、TrayDevices.stop、PanelModel.flushCaptureWrites、LogFile.write/flush。
状态与副作用：取消重连、停止 BLE、等待设备退休任务、刷新采集与日志 I/O。
并发及生命周期：MainActor；退出回调等待此 async 方法。
边界条件：观察者移除即使无活动设备仍执行。
算法及性能：O(设备数) stop/await。
需求及验证证据：R-01/R-03/R-11；无 Tray 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-applystatusitemlength-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.applyStatusItemLength()#method#private func applyStatusItemLength()
完整签名：private func applyStatusItemLength()。起止行：L133–L136；访问级别：private。
功能与设计目的：按设置决定状态栏格宽。
输入参数：settings.showWattsInMenuBar、fixedMenuBarWidth。
返回值与错误：Void。
实现流程：两项均 true 时设 58 点，否则 NSStatusItem.variableLength。
调用关系：直接调用者 init、toggleWatts、toggleFixedMenuBarWidth；被调 NSStatusItem.length setter。
状态与副作用：改菜单栏布局。
并发及生命周期：AppKit 主线程动作。
边界条件：图标模式不固定宽度。
算法及性能：O(1)。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-updatetitle-force-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)
完整签名：func updateTitle(force: Bool = false)。起止行：L141–L214；访问级别：internal。
功能与设计目的：渲染状态栏功率/图标、无障碍标签与 tooltip。
输入参数：force 为 true 时跳过内容键比较。
返回值与错误：Void；button 不存在时直接返回。
实现流程：按 settings.devices 顺序取设备；筛在线设备并合成功率；生成多设备行/标题/tooltip；图标模式写模板图；数字模式按阈值着色并可显示更新点；比对 key 后更新 attributedTitle。
调用关系：直接调用者 init、apply、toggleWatts、toggleFixedMenuBarWidth、afterUpdateCheck、showSelection；被调 WattStyle.text/total、NSStatusBarButton 属性。
状态与副作用：更新 accessibility label、image/title/toolTip；写 lastRenderedTitleKey。
并发及生命周期：由 controller UI 事件驱动；注释所述读数周期来自设备数据流，不在此建 timer。
边界条件：无在线设备时未配对/—/Σ—；大于 0.05W 才着色；新版本提示随 tooltip。
算法及性能：O(设备数) 汇总；key 未变化时不触发重排。
需求及验证证据：R-01/R-05/R-14；无 Tray 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-refreshmenustatus-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshMenuStatus()#method#func refreshMenuStatus()
完整签名：func refreshMenuStatus()。起止行：L216–L225；访问级别：internal。
功能与设计目的：同步右键菜单顶部活动设备状态。
输入参数：无。
返回值与错误：Void。
实现流程：无活动设备写「还没配对」；在线用 headline，离线优先展示 error，否则 status。
调用关系：由 apply、showSelection、showScheduleFeedback 延时回调、更新流程调用；读取 activeDevice/snapshot。
状态与副作用：写 statusLineItem.title。
并发及生命周期：UI 主线程。
边界条件：无 active 时不读取快照文本。
算法及性能：O(1)。
需求及验证证据：R-01/R-05；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showschedulefeedback-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showScheduleFeedback(_:)#method#private func showScheduleFeedback(_ message: String)
完整签名：private func showScheduleFeedback(_ message: String)。起止行：L227–L236；访问级别：private。
功能与设计目的：短暂显示定时动作反馈。
输入参数：反馈文本。
返回值与错误：Void。
实现流程：生成 UUID 并写当前菜单标题；8 秒后仅在 UUID 仍匹配时清除 id 并刷新状态。
调用关系：直接调用者 ClockSchedule.onFeedback 闭包；被调 refreshMenuStatus、DispatchQueue.main.asyncAfter。
状态与副作用：更新菜单状态行与 scheduleFeedbackID。
并发及生命周期：延时闭包弱捕获 self；新反馈会使旧回调失效。
边界条件：8 秒内又有新反馈时旧回调不覆盖。
算法及性能：O(1)。
需求及验证证据：R-09；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-buildmenu-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.buildMenu()#method#private func buildMenu()
完整签名：private func buildMenu()。起止行：L240–L288；访问级别：private。
功能与设计目的：构造状态、设备、显示、更新、安装与退出菜单。
输入参数：settings。
返回值与错误：Void。
实现流程：禁用自动启用；建状态行、面板/监测/设置/设备动作；建显示选项、日志/config、更新/登录项、安装、关于、退出。
调用关系：直接调用者 init；被调 item、refreshLoginAtStartupItem。
状态与副作用：写 NSMenuItem! 属性并设置初值/子菜单关系。
并发及生命周期：初始化时一次创建；菜单对象由 controller 持有。
边界条件：右键菜单在状态栏点击时临时挂载。
算法及性能：O(固定菜单项数)。
需求及验证证据：R-01；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirestatusitembutton-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wireStatusItemButton()#method#private func wireStatusItemButton()
完整签名：private func wireStatusItemButton()。起止行：L291–L296；访问级别：private。
功能与设计目的：让左键切面板、右键显示菜单。
输入参数：无。
返回值与错误：Void。
实现流程：取 button；设 target/action；设置左/右鼠标抬起事件。
调用关系：直接调用者 init；AppKit 动态调用 statusItemClicked。
状态与副作用：写 NSStatusBarButton target/action。
并发及生命周期：状态栏按钮存续期间有效。
边界条件：button nil 时返回。
算法及性能：O(1)。
需求及验证证据：R-01；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-statusitemclicked-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.statusItemClicked()#method#@objc private func statusItemClicked()
完整签名：@objc private func statusItemClicked()。起止行：L298–L313；访问级别：private。
功能与设计目的：分派状态栏主键/次键点击。
输入参数：无，读取 NSApp.currentEvent。
返回值与错误：Void。
实现流程：右键或 Control-click 时收面板、刷新设备菜单、临时挂菜单并 performClick 后摘除；否则切换 panel。
调用关系：NSStatusBarButton action 动态触发；被调 PanelController.close/toggle、refreshDeviceMenu。
状态与副作用：显示菜单或面板。
并发及生命周期：AppKit 事件回调。
边界条件：无 event 按左键路径。
算法及性能：O(设备数) 刷子菜单。
需求及验证证据：R-01/R-04；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-item-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.item(_:_:)#method#private func item(_ title: String, _ action: Selector) -> NSMenuItem
完整签名：private func item(_ title: String, _ action: Selector) -> NSMenuItem。起止行：L315–L319；访问级别：private。
功能与设计目的：创建 target 指向本 controller 的菜单项。
输入参数：标题、Selector。
返回值与错误：NSMenuItem。
实现流程：构造 item；target=self。
调用关系：直接调用者 buildMenu、refreshDeviceMenu；被调 NSMenuItem.init。
状态与副作用：创建菜单对象。
并发及生命周期：菜单持有 item。
边界条件：action selector 由调用点提供。
算法及性能：O(1)。
需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-refreshdevicemenu-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshDeviceMenu()#method#private func refreshDeviceMenu()
完整签名：private func refreshDeviceMenu()。起止行：L321–L342；访问级别：private。
功能与设计目的：刷新设备子菜单及活动设备动作。
输入参数：settings.devices 与设备快照。
返回值与错误：Void。
实现流程：逐设备生成启停/连接摘要项；选中项打勾；有活动设备时追加重配、改名、启停、忘记；最后追加添加设备并设 submenu。
调用关系：直接调用者 statusItemClicked；被调 item、selectDevice、runWizard、renameActiveDevice、toggleActiveDevice、forgetActiveDevice、addDevice。
状态与副作用：重建 NSMenu 并改 deviceMenuItem.title/submenu。
并发及生命周期：右键菜单弹出前同步构建。
边界条件：无活动设备时不显示活动设备操作。
算法及性能：O(设备数)。
需求及验证证据：R-04；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-selectmenudevice-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.selectMenuDevice(_:)#method#@objc private func selectMenuDevice(_ sender: NSMenuItem)
完整签名：@objc private func selectMenuDevice(_ sender: NSMenuItem)。起止行：L344–L346；访问级别：private。
功能与设计目的：读取菜单项代表的设备 id 并选择。
输入参数：sender。
返回值与错误：Void；无效 representedObject 不动作。
实现流程：String 解包后调用 selectDevice。
调用关系：NSMenuItem action 动态触发；被调 Devices.TrayController.selectDevice。
状态与副作用：成功时持久化选择并刷新面板。
并发及生命周期：AppKit 菜单回调。
边界条件：representedObject 非 String 时忽略。
算法及性能：O(1) 字典查询。
需求及验证证据：R-04；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglemenudevice-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleMenuDevice()#method#@objc private func toggleMenuDevice()
完整签名：@objc private func toggleMenuDevice()。起止行：L348–L348；访问级别：private。
功能与设计目的：菜单项代理当前设备启停。
输入参数：无。
返回值与错误：Void。
实现流程：调用 toggleActiveDevice。
调用关系：NSMenuItem action 动态触发；被调 Devices.TrayController.toggleActiveDevice。
状态与副作用：保存启用标记并启停 session。
并发及生命周期：同步 UI 回调。
边界条件：无 active device 时无动作。
算法及性能：O(1) 不含保存。
需求及验证证据：R-04；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showpanel-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showPanel()#method#@objc private func showPanel()
完整签名：@objc private func showPanel()。起止行：L350–L352；访问级别：private。
功能与设计目的：切换功率面板。
输入参数：无。
返回值与错误：Void。
实现流程：panel.toggle(relativeTo: statusItem.button)。
调用关系：菜单 action 动态触发；被调 PanelController.toggle。
状态与副作用：开关浮动面板。
并发及生命周期：AppKit 主线程。
边界条件：定位锚点可选。
算法及性能：O(1)。
需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showdashboard-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showDashboard()#method#@objc private func showDashboard()
完整签名：@objc private func showDashboard()。起止行：L354–L357；访问级别：private。
功能与设计目的：从托盘打开主监测窗口。
输入参数：无。
返回值与错误：Void。
实现流程：关 panel，再调用 onShowDashboard。
调用关系：菜单 action；调用 PanelModel.onShowDashboard。
状态与副作用：关闭浮层并展示窗口。
并发及生命周期：主线程。
边界条件：callback nil 时无窗口动作。
算法及性能：O(1)。
需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showsettings-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showSettings()#method#@objc private func showSettings()
完整签名：@objc private func showSettings()。起止行：L360–L363；访问级别：private。
功能与设计目的：显示活动设备设置窗口。
输入参数：无。
返回值与错误：Void。
实现流程：先关 panel；调用 SettingsController.shared.show(panelModel:device:schedule:)。
调用关系：菜单 action 与 PanelModel callback；被调 SettingsController.show。
状态与副作用：打开设备设置窗。
并发及生命周期：主线程窗口操作。
边界条件：activeDevice 可 nil。
算法及性能：O(1)。
需求及验证证据：R-01/R-08/R-09；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-reconnect-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.reconnect()#method#@objc private func reconnect()
完整签名：@objc private func reconnect()。起止行：L365–L368；访问级别：private。
功能与设计目的：请求活动会话立即重连。
输入参数：无。
返回值与错误：Void；无 session 时结束。
实现流程：取 activeDevice.session；Task await reconnectNow。
调用关系：菜单与 PanelModel.onReconnect 动作；被调 DeviceSession.reconnectNow。
状态与副作用：蓝牙连接尝试。
并发及生命周期：异步 Task 不保存在属性。
边界条件：会话不存在不动作。
算法及性能：成本由 BLE 连接流程决定。
需求及验证证据：R-03；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglewatts-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleWatts()#method#@objc private func toggleWatts()
完整签名：@objc private func toggleWatts()。起止行：L370–L377；访问级别：private。
功能与设计目的：切换菜单栏数字/图标展示。
输入参数：无。
返回值与错误：Void；保存失败弹 alert 并返回。
实现流程：saveSettings 翻转 flag；更新勾选；重算长度；强制重画。
调用关系：菜单 action；被调 saveSettings、presentAlert、applyStatusItemLength、updateTitle。
状态与副作用：写 config.json 与 status item。
并发及生命周期：主线程。
边界条件：保存失败时 UI 不更新。
算法及性能：O(1)。
需求及验证证据：R-01/R-15；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglefixedmenubarwidth-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleFixedMenuBarWidth()#method#@objc private func toggleFixedMenuBarWidth()
完整签名：@objc private func toggleFixedMenuBarWidth()。起止行：L380–L387；访问级别：private。
功能与设计目的：切换 58 点固定宽度。
输入参数：无。
返回值与错误：Void；保存失败提示。
实现流程：持久化翻转；改勾选；重算长度与标题；写日志。
调用关系：菜单 action；被调 saveSettings、presentAlert、applyStatusItemLength、updateTitle、LogFile.write。
状态与副作用：配置、菜单和日志更新。
并发及生命周期：主线程。
边界条件：保存失败不应用新值。
算法及性能：O(1)。
需求及验证证据：R-01/R-15；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglealwaysontop-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleAlwaysOnTop()#method#@objc private func toggleAlwaysOnTop()
完整签名：@objc private func toggleAlwaysOnTop()。起止行：L391–L397；访问级别：private。
功能与设计目的：切换功率面板层级。
输入参数：无。
返回值与错误：Void；保存失败提示。
实现流程：持久化翻转；更新勾选；调用 panel.setAlwaysOnTop；记录日志。
调用关系：菜单 action；被调 saveSettings、presentAlert、PanelController.setAlwaysOnTop、LogFile.write。
状态与副作用：改 config 与窗口 level。
并发及生命周期：主线程。
边界条件：仅保存成功才更改 panel。
算法及性能：O(1)。
需求及验证证据：R-01/R-15；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-didwake-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake()#method#@objc private func didWake()
完整签名：@objc private func didWake()。起止行：L401–L424；访问级别：private。
功能与设计目的：睡眠唤醒后重建 BLE 会话并恢复 schedule。
输入参数：无。
返回值与错误：Void；取消路径直接结束。
实现流程：60 秒节流；取消旧唤醒任务；suspend schedule；主 actor task 按字典顺序取 session；逐个 reconnectNow、取 snapshot、identity 对比后 apply；全部完成才 resume。
调用关系：NSWorkspace.didWakeNotification 动态触发；被调 DeviceSession.reconnectNow/snapshot、apply、ClockSchedule.suspend/resume。
状态与副作用：更新 lastWakeReconnect/wakeReconnectTask，串行蓝牙重连。
并发及生命周期：MainActor Task；每步检查取消与 session 身份。
边界条件：60 秒内唤醒忽略；睡眠时取消；session 被替换则跳过。
算法及性能：O(设备数) 串行网络/蓝牙等待。
需求及验证证据：R-03；无 Tray 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-willsleep-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.willSleep()#method#@objc private func willSleep()
完整签名：@objc private func willSleep()。起止行：L426–L431；访问级别：private。
功能与设计目的：睡眠时停掉定时及唤醒重连。
输入参数：无。
返回值与错误：Void。
实现流程：清 lastWakeReconnect；取消并清 wakeReconnectTask；schedule.suspend。
调用关系：NSWorkspace.willSleepNotification 动态触发；被调 ClockSchedule.suspend。
状态与副作用：停止 timer/连接任务。
并发及生命周期：系统通知回调。
边界条件：无活动任务时仍清空状态。
算法及性能：O(1)。
需求及验证证据：R-03/R-09；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-timezonechanged-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.timeZoneChanged()#method#@objc private func timeZoneChanged()
完整签名：@objc private func timeZoneChanged()。起止行：L432–L432；访问级别：private。
功能与设计目的：时区变化时重算本机定时规则。
输入参数：无。
返回值与错误：Void。
实现流程：schedule.timeZoneChanged。
调用关系：NotificationCenter .NSSystemTimeZoneDidChange 动态触发；被调 ClockSchedule.timeZoneChanged。
状态与副作用：可能重算/保存每日规则 timer。
并发及生命周期：系统通知回调。
边界条件：awake=false 时由 schedule 忽略。
算法及性能：由规则数决定。
需求及验证证据：R-09；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-presentationchanged-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.presentationChanged(_:)#method#@objc private func presentationChanged(_ notification: Notification)
完整签名：@objc private func presentationChanged(_ notification: Notification)。起止行：L433–L435；访问级别：private。
功能与设计目的：面板可见/激活变化时同步 snapshot。
输入参数：Notification，不读内容。
返回值与错误：Void。
实现流程：PanelModel.isPresenting 且 model.snapshot 与当前快照不同才赋值。
调用关系：NSApplication.didBecomeActive、NSWindow.didChangeOcclusionState 动态触发；读取 PanelModel 与 snapshot。
状态与副作用：可能发布 panel model snapshot。
并发及生命周期：AppKit 通知回调。
边界条件：不在呈现时不发布。
算法及性能：O(1)。
需求及验证证据：R-05；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-runwizard-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.runWizard()#method#@objc private func runWizard()
完整签名：@objc private func runWizard()。起止行：L437–L437；访问级别：private。
功能与设计目的：对当前设备重配。
输入参数：无。
返回值与错误：Void。
实现流程：showWizard(for: activeDevice)。
调用关系：设备菜单动态 action；被调 Devices.TrayController.showWizard。
状态与副作用：打开配对窗口。
并发及生命周期：主线程。
边界条件：活动设备 nil 时参数为 nil，转为添加流程。
算法及性能：O(1)。
需求及验证证据：R-04；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-adddevice-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.addDevice()#method#@objc private func addDevice()
完整签名：@objc private func addDevice()。起止行：L438–L438；访问级别：private。
功能与设计目的：启动新设备配对。
输入参数：无。
返回值与错误：Void。
实现流程：showWizard(for: nil)。
调用关系：菜单、设备子菜单及 PanelModel.onAddDevice；被调 Devices.TrayController.showWizard。
状态与副作用：打开向导。
并发及生命周期：主线程。
边界条件：target nil 表示添加设备。
算法及性能：O(1)。
需求及验证证据：R-04；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-openlog-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.openLog()#method#@objc private func openLog()
完整签名：@objc private func openLog()。起止行：L440–L446；访问级别：private。
功能与设计目的：用系统默认应用打开 tray.log。
输入参数：无。
返回值与错误：Void；NSWorkspace.open 结果不检查。
实现流程：若文件不存在创建空文件；open URL。
调用关系：菜单 action；读 AppSettings.logURL；被调 FileManager.createFile、NSWorkspace.open。
状态与副作用：可能创建日志文件并请求打开。
并发及生命周期：主线程同步动作。
边界条件：日志目录创建由 LogFile 写入负责；此处仅建文件。
算法及性能：O(1)。
需求及验证证据：R-15；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showconfig-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showConfig()#method#@objc private func showConfig()
完整签名：@objc private func showConfig()。起止行：L448–L450；访问级别：private。
功能与设计目的：在 Finder 中选中配置文件。
输入参数：无。
返回值与错误：Void；系统打开结果未读取。
实现流程：NSWorkspace.activateFileViewerSelecting([AppSettings.fileURL])。
调用关系：菜单 action；被调 AppSettings.fileURL、NSWorkspace。
状态与副作用：请求 Finder 选择 config.json。
并发及生命周期：同步系统调用。
边界条件：文件可能不存在。
算法及性能：O(1)。
需求及验证证据：R-15；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-refreshupdateitem-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshUpdateItem()#method#private func refreshUpdateItem()
完整签名：private func refreshUpdateItem()。起止行：L468–L477；访问级别：private。
功能与设计目的：依 newVersion 改菜单更新项标题与图标。
输入参数：newVersion。
返回值与错误：Void；item 尚未建成时返回。
实现流程：空版本清标题/图；有版本设下载标题与红点。
调用关系：afterUpdateCheck；被调于版本状态变化后。
状态与副作用：写 checkUpdateItem。
并发及生命周期：主线程菜单刷新。
边界条件：item nil 时不动作。
算法及性能：O(1)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-checkupdates-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.checkUpdates()#method#@objc private func checkUpdates()
完整签名：@objc private func checkUpdates()。起止行：L479–L481；访问级别：private。
功能与设计目的：手动更新菜单入口。
输入参数：无。
返回值与错误：Void。
实现流程：performUpdateCheck(automatically: false)。
调用关系：菜单动态 action；被调 performUpdateCheck。
状态与副作用：可能发起 GitHub 请求并弹结果对话框。
并发及生命周期：异步查。
边界条件：已有查询时内部忽略。
算法及性能：由查询器决定。
需求及验证证据：R-14；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-performupdatecheck-automatically-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.performUpdateCheck(automatically:)#method#private func performUpdateCheck(automatically: Bool)
完整签名：private func performUpdateCheck(automatically: Bool)。起止行：L483–L493；访问级别：private。
功能与设计目的：发起合并更新查询并区分自动/手动反馈。
输入参数：automatically 决定失败是否弹窗。
返回值与错误：Void；结果回调进入 afterUpdateCheck。
实现流程：checkingUpdate 时返回；置标记和状态行；MainActor Task await latestMacRelease；复位标记并处理结果。
调用关系：直接调用者 checkUpdates、start 的延迟闭包；被调 UpdateChecker.latestMacRelease、afterUpdateCheck。
状态与副作用：改 checkingUpdate/statusLineItem。
并发及生命周期：主 actor task；controller 弱捕获。
边界条件：重复查询不再发起。
算法及性能：O(1) 协调；网络由 UpdateChecker 处理。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.afterUpdateCheck(_:automatically:)#method#private func afterUpdateCheck(_ outcome: UpdateChecker.Outcome, automatically: Bool)
完整签名：private func afterUpdateCheck(_ outcome: UpdateChecker.Outcome, automatically: Bool)。起止行：L495–L523；访问级别：private。
功能与设计目的：将更新结果映射到菜单提示、日志与手动对话框。
输入参数：Outcome 与自动标记。
返回值与错误：Void；失败记录日志，手动模式提示。
实现流程：先恢复菜单状态；failed 写日志/可选 alert；found 比版本；无新版时清旧标记并可提示；有新版时写版本、刷新菜单/标题，手动模式调用 offerUpdate。
调用关系：直接调用者 performUpdateCheck；被调 refreshMenuStatus、UpdateChecker.isNewer、refreshUpdateItem、updateTitle、presentAlert、offerUpdate。
状态与副作用：更新 newVersion、菜单标题、状态栏标题与日志。
并发及生命周期：MainActor 上的 Task 调用。
边界条件：自动模式不弹新版本对话框。
算法及性能：O(版本段数)。
需求及验证证据：R-14；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-offerupdate-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.offerUpdate(_:)#method#private func offerUpdate(_ release: UpdateChecker.Release)
完整签名：private func offerUpdate(_ release: UpdateChecker.Release)。起止行：L525–L545；访问级别：private。
功能与设计目的：询问用户是否安装新版。
输入参数：release。
返回值与错误：Void；安装错误弹 alert。
实现流程：显示双按钮 alert；确认后状态行写下载中；MainActor Task await downloadAndInstall；成功记交接，失败记日志、恢复状态并提示。
调用关系：direct caller afterUpdateCheck；被调 CukControlUpdater.downloadAndInstall、refreshMenuStatus、presentAlert、LogFile.write。
状态与副作用：弹窗、下载/安装、日志；成功退出旧 App。
并发及生命周期：Task 弱捕获 controller。
边界条件：取消按钮不启动更新。
算法及性能：由 updater 处理。
需求及验证证据：R-14；无 UI 测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-presentalert-title-text-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.presentAlert(title:text:)#method#private func presentAlert(title: String, text: String)
完整签名：private func presentAlert(title: String, text: String)。起止行：L547–L554；访问级别：private。
功能与设计目的：呈现单按钮提示并激活 App。
输入参数：标题、正文。
返回值与错误：Void；modal 系统调用。
实现流程：建 NSAlert、设文案/按钮、activate、runModal。
调用关系：由菜单保存、更新、安装方法调用；被调 AppKit NSAlert。
状态与副作用：激活应用并阻塞当前线程至关闭。
并发及生命周期：需 UI 主线程。
边界条件：单按钮「知道了」。
算法及性能：常量级。
需求及验证证据：R-01；无直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglecheckupdatesonstart-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleCheckUpdatesOnStart()#method#@objc private func toggleCheckUpdatesOnStart()
完整签名：@objc private func toggleCheckUpdatesOnStart()。起止行：L556–L563；访问级别：private。
功能与设计目的：切换启动后延迟查询。
输入参数：无。
返回值与错误：Void；保存失败弹提示。
实现流程：持久化翻转 setting；成功更新菜单 state。
调用关系：菜单动态 action；被调 saveSettings、presentAlert。
状态与副作用：写 config.json。
并发及生命周期：主线程。
边界条件：保存失败保留旧勾选状态。
算法及性能：O(1)。
需求及验证证据：R-14/R-15；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-refreshloginatstartupitem-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshLoginAtStartupItem()#method#private func refreshLoginAtStartupItem()
完整签名：private func refreshLoginAtStartupItem()。起止行：L565–L568；访问级别：private。
功能与设计目的：同步登录启动菜单项的可用性和勾选。
输入参数：当前 bundle URL 与 SMAppService 状态。
返回值与错误：Void。
实现流程：仅 bundle 等于 destination 时启用；status 为 enabled 时勾选。
调用关系：直接调用者 buildMenu、toggleLoginAtStartup、installApp；被调 Bundle.main、SMAppService.mainApp.status。
状态与副作用：改菜单项 enabled/state。
并发及生命周期：菜单构建或动作后读取。
边界条件：其他 app 路径禁用该项；requiresApproval 显示为 off。
算法及性能：O(1)。
需求及验证证据：R-13；无系统登录项测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-toggleloginatstartup-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleLoginAtStartup()#method#@objc private func toggleLoginAtStartup()
完整签名：@objc private func toggleLoginAtStartup()。起止行：L570–L580；访问级别：private。
功能与设计目的：通过 ServiceManagement 注册或取消主应用登录项。
输入参数：无。
返回值与错误：Void；SMAppService 抛错时显示提示。
实现流程：取 mainApp service；enabled 则 unregister，否则 register；刷新菜单状态；requiresApproval 时打开系统登录项设置。
调用关系：菜单 action；被调 SMAppService.mainApp.register/unregister、openSystemSettingsLoginItems、refreshLoginAtStartupItem、presentAlert。
状态与副作用：委托 macOS 改登录项注册。
并发及生命周期：同步系统 API。
边界条件：系统审批与启动时机由 macOS 决定。
算法及性能：O(1)。
需求及验证证据：R-13；无系统行为测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-installapp-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.installApp()#method#@objc private func installApp()
完整签名：@objc private func installApp()。起止行：L582–L605；访问级别：private。
功能与设计目的：把当前 app 安装或替换到 /Applications/CukControl.app。
输入参数：无。
返回值与错误：Void；文件错误提示。
实现流程：若已在目标则提示并返回；目标存在时询问替换；copyCurrentApp；成功提示、刷新登录项、terminate 当前 App；失败呈现错误。
调用关系：菜单动态 action；被调 CukControlInstaller.copyCurrentApp、presentAlert、refreshLoginAtStartupItem。
状态与副作用：复制/替换应用 bundle；配置与采集目录在源码中保持独立路径。
并发及生命周期：同步文件操作；成功后结束当前进程。
边界条件：替换前可取消。
算法及性能：O(app bundle 大小)。
需求及验证证据：R-12；无安装测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showabout-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showAbout()#method#@objc private func showAbout()
完整签名：@objc private func showAbout()。起止行：L607–L609；访问级别：private。
功能与设计目的：从托盘打开 About。
输入参数：无。
返回值与错误：Void。
实现流程：AboutController.shared.show。
调用关系：菜单 action；被调 AboutController.show。
状态与副作用：显示窗口。
并发及生命周期：主线程。
边界条件：controller 单例持有窗口。
算法及性能：O(1)。
需求及验证证据：R-01/R-14；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-quit-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.quit()#method#@objc private func quit()
完整签名：@objc private func quit()。起止行：L611–L613；访问级别：private。
功能与设计目的：请求应用退出。
输入参数：无。
返回值与错误：Void。
实现流程：NSApp.terminate(nil)。
调用关系：菜单 action；NSApplicationDelegate.applicationShouldTerminate 随后动态调用。
状态与副作用：触发 shutdown 生命周期。
并发及生命周期：由 AppKit 管理延迟退出。
边界条件：清理在 AppDelegate 委托中进行。
算法及性能：O(1) 请求。
需求及验证证据：R-01；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-method-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()
完整签名：private func wirePanel()。起止行：L617–L693；访问级别：private。
功能与设计目的：把 PanelModel 动作接回设备、设置、曲线与采集流程。
输入参数：panel.model、settings。
返回值与错误：Void；保存失败写 model.error 或日志。
实现流程：绑定配对/增删改选设备、控制、退出；初始化轮询/曲线/展示/报告设置；分别绑定持久化回调；连接关于/设置/采集动作。
调用关系：直接调用者 init；被调本文件动作方法、saveSettings、DeviceSession 控制、AboutController.show、SettingsController.show、PanelModel.saveCaptures。
状态与副作用：为 PanelModel 写大量 escaping 闭包；设置初始显示值；成功保存后更新会话轮询等。
并发及生命周期：闭包由 panel.model 持有并弱捕获 controller；BLE 方法通过 Task 异步。
边界条件：持久化失败时将对应值还原到 settings 或写错误。
算法及性能：固定数量回调绑定，设备轮询更新 O(设备数)。
需求及验证证据：R-01/R-02/R-04/R-06/R-07/R-10/R-11/R-15；无 Tray 直接测试；未验证：本轮未执行测试或构建。

## 闭包实现体（CSV）

<a id="sym-traycontroller-traycontroller-init-settings-closure-schedule-onfeedback-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init(settings:).closure@schedule-onfeedback#closure#closure($0)#callsite#schedule.onFeedback =
完整签名：closure($0)。起止行：L52–L52；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init(settings:)#initializer#init(settings: AppSettings)。 语法位置：L52–L52，源码调用点 schedule.onFeedback = { [weak self] in self?.showScheduleFeedback($0) }。 触发条件：ClockSchedule 规则结果产生反馈时调用 onFeedback。 捕获值：[weak self]；弱捕获控制器；message 为参数。
功能与设计目的：将定时反馈 message 转给 showScheduleFeedback；weak self。
输入参数：message: String（定时反馈文本）
返回值与错误：Void；不抛错；self 已释放时弱引用跳过转发。
实现流程：将定时反馈 message 转给 showScheduleFeedback；weak self。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init#initializer#init(settings: AppSettings)；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showScheduleFeedback(_:)#method#private func showScheduleFeedback(_ message: String)。
状态与副作用：将定时反馈 message 转给 showScheduleFeedback
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时跳过转发。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-init-settings-closure-settingscontroller-shared-onlog-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init(settings:).closure@settingscontroller-shared-onlog#closure#closure(line)#callsite#SettingsController.shared.onLog =
完整签名：closure(line)。起止行：L58–L58；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init(settings:)#initializer#init(settings: AppSettings)。 语法位置：L58–L58，源码调用点 SettingsController.shared.onLog = { [weak self] line in self?.log.write(line) }。 触发条件：SettingsController 记录日志时调用共享 onLog。 捕获值：[weak self]；弱捕获控制器；line 为参数。
功能与设计目的：将设置窗口日志 line 写入 LogFile；weak self。
输入参数：line: String（日志文本）
返回值与错误：Void；不抛错。
实现流程：将设置窗口日志 line 写入 LogFile；weak self。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.init#initializer#init(settings: AppSettings)；被调者 src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:)#method#public func write(_ line: String)。
状态与副作用：将设置窗口日志 line 写入 LogFile
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不写日志。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-start-closure-schedule-save-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start().closure@schedule-save#closure#closure(rules)#callsite#schedule.save =
完整签名：closure(rules)。起止行：L69–L69；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()。 语法位置：L69–L69，源码调用点 schedule.save = { [weak self] rules in try self?.saveSettings { $0.clockRules = rules } }。 触发条件：ClockSchedule.persist 需要保存规则时调用 schedule.save。 捕获值：[weak self]；弱捕获控制器；rules 为参数。
功能与设计目的：将新 clockRules 交给 saveSettings 持久化；weak self。
输入参数：rules: [ClockRule]
返回值与错误：Void；保存错误向 ClockSchedule 调用方传播；self 已释放时跳过。
实现流程：将新 clockRules 交给 saveSettings 持久化；weak self。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：将新 clockRules 交给 saveSettings 持久化
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时跳过保存；保存错误向 schedule 调用方传播。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父方法需求编号：R-01；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-start-closure-schedule-save-closure-schedule-save-weak-self-rules-in-try-self-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start().closure@schedule-save.closure@schedule-save-weak-self-rules-in-try-self-savesettings#closure#closure($0)#callsite#schedule.save = { [weak self] rules in try self?.saveSettings
完整签名：closure($0)。起止行：L69–L69；访问级别：词法闭包。
父实现体：TrayController.start().closure@schedule-save；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start().closure@schedule-save#closure#closure(rules)#callsite#schedule.save =</code>。
功能与设计目的：对 AppSettings.clockRules 赋 rules，不直接写文件。
输入参数：$0: inout AppSettings
返回值与错误：Void；仅修改 inout AppSettings。
实现流程：对 AppSettings.clockRules 赋 rules，不直接写文件。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；对 AppSettings.clockRules 赋 rules，不直接写文件。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：只改配置副本，不独立写盘。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父方法需求编号：R-01；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-start-closure-schedule-connectedsession-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start().closure@schedule-connectedsession#closure#closure(id)#callsite#schedule.connectedSession =
完整签名：closure(id)。起止行：L70–L73；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()。 语法位置：L70–L73，源码调用点 schedule.connectedSession = { [weak self] id in。 触发条件：ClockSchedule.step 查询设备连接 session。 捕获值：[weak self]；弱捕获控制器；id 为参数。
功能与设计目的：按设备 id 取 connected session；未连接返回 nil；weak self。
输入参数：id: String（设备 ID）
返回值与错误：DeviceSession?；设备缺失或未连接时 nil。
实现流程：按设备 id 取 connected session；未连接返回 nil；weak self。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：按设备 id 取 connected session；未连接返回 nil
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：设备缺失或 snapshot.connected=false 时返回 nil。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父方法需求编号：R-01；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-start-closure-dispatchqueue-main-asyncafter-deadline-now-8-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start().closure@dispatchqueue-main-asyncafter-deadline-now-8#closure#closure()#callsite#DispatchQueue.main.asyncAfter(deadline: .now() + 8)
完整签名：closure()。起止行：L94–L96；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()。 语法位置：L94–L96，源码调用点 DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in。 触发条件：应用启用启动更新检查后，主队列延迟 8 秒执行。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：延迟 8 秒后自动检查更新。
输入参数：无显式参数
返回值与错误：Void；不抛错。
实现流程：8 秒后调用 performUpdateCheck(automatically: true)。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.start()#method#func start()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.performUpdateCheck(automatically:)#method#private func performUpdateCheck(automatically: Bool)。
状态与副作用：延迟 8 秒后自动检查更新。
并发及生命周期：主队列保留闭包至 8 秒延时触发；弱捕获 self。
边界条件：self 已释放时不发起检查；延时固定 8 秒。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父方法需求编号：R-01；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-closure-private-static-let-powericon-nsimage-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.closure@private-static-let-powericon-nsimage#closure#closure()#callsite#private static let powerIcon: NSImage? =
完整签名：closure()。起止行：L117–L123；访问级别：词法闭包。
父实现体：父实现体：TrayController 静态属性初始化器；当前索引没有独立属性父符号 ID。 语法位置：L117–L123，源码调用点 private static let powerIcon: NSImage? = {。 触发条件：首次读取静态属性 powerIcon 时初始化。 捕获值：无捕获值。
功能与设计目的：构建 bolt.fill 模板 NSImage；无捕获。
输入参数：无显式参数
返回值与错误：NSImage?；系统无 bolt.fill 符号时 nil。
实现流程：构建 bolt.fill 模板 NSImage；无捕获。
调用关系：直接调用者 父实现体 TrayController；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：构建 bolt.fill 模板 NSImage
并发及生命周期：静态属性首次访问时初始化一次，随后复用图像值。
边界条件：系统找不到 bolt.fill 时返回 nil。
算法及性能：固定数量的 AppKit 图像构造/绘制调用，无动态集合遍历。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-all-settings-devices-compactmap-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:).closure@let-all-settings-devices-compactmap#closure#closure($0)#callsite#let all = settings.devices.compactMap
完整签名：closure($0)。起止行：L143–L143；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)。 语法位置：L143–L143，源码调用点 let all = settings.devices.compactMap { devices[$0.id] }。 触发条件：updateTitle 对配置设备调用 compactMap。 捕获值：隐式捕获 self 读取 devices；profile 为参数。
功能与设计目的：按 profile id 查设备字典；丢弃缺失设备。
输入参数：profile: DeviceProfile
返回值与错误：TrayDevice?；字典无设备时 nil。
实现流程：按 profile id 查设备字典；丢弃缺失设备。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；按 profile id 查设备字典；丢弃缺失设备。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：profile.id 无字典项时 compactMap 丢弃。
算法及性能：单项闭包 O(1)；父集合遍历累计 O(n)，n 为设备数；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-online-all-filter-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:).closure@let-online-all-filter#closure#closure($0)#callsite#let online = all.filter
完整签名：closure($0)。起止行：L144–L144；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)。 语法位置：L144–L144，源码调用点 let online = all.filter { $0.snapshot.connected }。 触发条件：updateTitle 对现存设备调用 filter。 捕获值：无捕获值；device 为参数。
功能与设计目的：只保留 connected 快照。
输入参数：device: TrayDevice
返回值与错误：Bool；等于 snapshot.connected。
实现流程：只保留 connected 快照。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；只保留 connected 快照。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：仅保留 connected=true。
算法及性能：单项闭包 O(1)；父集合遍历累计 O(n)，n 为设备数；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-watts-online-reduce-0-0-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:).closure@let-watts-online-reduce-0-0#closure#closure($0, $1)#callsite#let watts = online.reduce(0.0)
完整签名：closure($0, $1)。起止行：L145–L145；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)。 语法位置：L145–L145，源码调用点 let watts = online.reduce(0.0) { $0 + $1.snapshot.totalWatts }。 触发条件：updateTitle 对在线设备调用 reduce。 捕获值：无捕获值；累计值及设备为参数。
功能与设计目的：把在线 totalWatts 求和。
输入参数：$0: Double 累计值；$1: TrayDevice
返回值与错误：Double；空集合初值为 0.0。
实现流程：把在线 totalWatts 求和。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 Swift 标准库 Sequence.reduce。
状态与副作用：无共享状态修改；把在线 totalWatts 求和。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：空集合返回 0.0。
算法及性能：单项闭包 O(1)；父集合遍历累计 O(n)，n 为设备数；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-lines-all-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:).closure@let-lines-all-map#closure#closure(device)#callsite#let lines = all.map
完整签名：closure(device)。起止行：L148–L150；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)。 语法位置：L148–L150，源码调用点 let lines = all.map { device in。 触发条件：updateTitle 对设备数组调用 map。 捕获值：无捕获值；device 为参数。
功能与设计目的：生成每台设备的 label 与连接/停用状态文本。
输入参数：device: TrayDevice
返回值与错误：String；每台设备一行文本。
实现流程：生成每台设备的 label 与连接/停用状态文本。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；生成每台设备的 label 与连接/停用状态文本。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：空设备数组返回空数组。
算法及性能：单项闭包 O(1)；父集合遍历累计 O(n)，n 为设备数；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-updatetitle-force-closure-let-colorkey-color-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:).closure@let-colorkey-color-map#closure#closure($0)#callsite#let colorKey = color.map
完整签名：closure($0)。起止行：L183–L185；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)。 语法位置：L183–L185，源码调用点 let colorKey = color.map {。 触发条件：color 非 nil 时调用 Optional.map。 捕获值：无捕获值；color 为输入。
功能与设计目的：将 NSColor 分量编码进内容键。
输入参数：$0: NSColor
返回值与错误：String；输出 RGB 分量文本。
实现流程：将 NSColor 分量编码进内容键。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.updateTitle(force:)#method#func updateTitle(force: Bool = false)；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；将 NSColor 分量编码进内容键。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：color=nil 时跳过闭包，外层使用 auto。
算法及性能：单次 Optional 转换 O(1)；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-refreshmenustatus-closure-snapshot-error-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshMenuStatus().closure@snapshot-error-map#closure#closure($0)#callsite#: (snapshot.error.map
完整签名：closure($0)。起止行：L223–L223；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshMenuStatus()#method#func refreshMenuStatus()。 语法位置：L223–L223，源码调用点 : (snapshot.error.map { "没连上：" + $0 } ?? snapshot.status)。 触发条件：snapshot.error 非 nil 时调用 Optional.map。 捕获值：无捕获值；error 为输入。
功能与设计目的：给离线 error 加「没连上」前缀。
输入参数：$0: String 错误文本
返回值与错误：String；输出带前缀的错误文本。
实现流程：给离线 error 加「没连上」前缀。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshMenuStatus()#method#func refreshMenuStatus()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；给离线 error 加「没连上」前缀。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：error=nil 时跳过闭包，外层使用 snapshot.status。
算法及性能：单次 Optional 转换 O(1)；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-showschedulefeedback-closure-dispatchqueue-main-asyncafter-deadline-now-8-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showScheduleFeedback(_:).closure@dispatchqueue-main-asyncafter-deadline-now-8#closure#closure()#callsite#DispatchQueue.main.asyncAfter(deadline: .now() + 8)
完整签名：closure()。起止行：L231–L235；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showScheduleFeedback(_:)#method#private func showScheduleFeedback(_ message: String)。 语法位置：L231–L235，源码调用点 DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [weak self] in。 触发条件：scheduleFeedbackID 写入后由主队列延时 8 秒触发。 捕获值：[weak self]；弱捕获控制器；捕获当前 UUID。
功能与设计目的：UUID 仍匹配时清除反馈并刷新菜单。
输入参数：无显式参数
返回值与错误：Void；不抛错。
实现流程：UUID 仍匹配时清除反馈并刷新菜单。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showScheduleFeedback(_:)#method#private func showScheduleFeedback(_ message: String)；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshMenuStatus()#method#func refreshMenuStatus()。
状态与副作用：UUID 仍匹配时清除反馈并刷新菜单。
并发及生命周期：主队列保留闭包至 8 秒延时触发；弱捕获 self。
边界条件：反馈 UUID 已变化时旧回调返回。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-refreshdevicemenu-closure-let-summary-profile-enabled-devices-profile-id-flatmap-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshDeviceMenu().closure@let-summary-profile-enabled-devices-profile-id-flatmap#closure#closure($0)#callsite#let summary = !profile.enabled ? "已停用" : devices[profile.id].flatMap {
完整签名：closure($0)。起止行：L324–L326；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshDeviceMenu()#method#private func refreshDeviceMenu()。 语法位置：L324–L326，源码调用点 let summary = !profile.enabled ? "已停用" : devices[profile.id].flatMap {。 触发条件：refreshDeviceMenu 为 profile 计算摘要。 捕获值：无捕获值；设备为输入。
功能与设计目的：已连接时读取 totalText，否则 nil。
输入参数：$0: TrayDevice
返回值与错误：String?；无设备或未连接时 nil。
实现流程：已连接时读取 totalText，否则 nil。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshDeviceMenu()#method#private func refreshDeviceMenu()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；已连接时读取 totalText，否则 nil。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：停用走停用文案；无连接时显示未连接。
算法及性能：单次 Optional 转换 O(1)；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-reconnect-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.reconnect().closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L367–L367；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.reconnect()#method#@objc private func reconnect()。 语法位置：L367–L367，源码调用点 Task { await s.reconnectNow() }。 触发条件：重连菜单动作创建 Task。 捕获值：强捕获 session s 至重连完成。
功能与设计目的：在后台 Task 请求 session.reconnectNow。
输入参数：无显式参数
返回值与错误：Void；Task 完成时结束。
实现流程：在后台 Task 请求 session.reconnectNow。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.reconnect()#method#@objc private func reconnect()；被调者 src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reconnectNow()#method#public func reconnectNow()。
状态与副作用：在后台 Task 请求 session.reconnectNow。
并发及生命周期：非结构化 Task 异步运行；强持有 session 至重连完成，句柄未保存。
边界条件：session 已由父方法取得；Task 句柄未保存。
算法及性能：闭包调度 O(1)；网络/BLE 操作耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglewatts-closure-do-try-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleWatts().closure@do-try-savesettings#closure#closure($0)#callsite#do { try saveSettings
完整签名：closure($0)。起止行：L371–L371；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleWatts()#method#@objc private func toggleWatts()。 语法位置：L371–L371，源码调用点 do { try saveSettings { $0.showWattsInMenuBar.toggle() } }。 触发条件：功率显示开关保存时调用。 捕获值：无捕获值；inout AppSettings 为参数。
功能与设计目的：将当前开关字段写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；不抛错。
实现流程：将当前开关字段写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleWatts()#method#@objc private func toggleWatts()；被调者 src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将当前开关字段写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅翻转字段；保存失败由父方法处理。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglefixedmenubarwidth-closure-do-try-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleFixedMenuBarWidth().closure@do-try-savesettings#closure#closure($0)#callsite#do { try saveSettings
完整签名：closure($0)。起止行：L381–L381；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleFixedMenuBarWidth()#method#@objc private func toggleFixedMenuBarWidth()。 语法位置：L381–L381，源码调用点 do { try saveSettings { $0.fixedMenuBarWidth.toggle() } }。 触发条件：固定宽度开关保存时调用。 捕获值：无捕获值；inout AppSettings 为参数。
功能与设计目的：将当前开关字段写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；不抛错。
实现流程：将当前开关字段写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleFixedMenuBarWidth()#method#@objc private func toggleFixedMenuBarWidth()；被调者 src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将当前开关字段写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅翻转字段；保存失败由父方法处理。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglealwaysontop-closure-do-try-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleAlwaysOnTop().closure@do-try-savesettings#closure#closure($0)#callsite#do { try saveSettings
完整签名：closure($0)。起止行：L392–L392；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleAlwaysOnTop()#method#@objc private func toggleAlwaysOnTop()。 语法位置：L392–L392，源码调用点 do { try saveSettings { $0.alwaysOnTop.toggle() } }。 触发条件：置顶开关保存时调用。 捕获值：无捕获值；inout AppSettings 为参数。
功能与设计目的：将当前开关字段写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；不抛错。
实现流程：将当前开关字段写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleAlwaysOnTop()#method#@objc private func toggleAlwaysOnTop()；被调者 src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将当前开关字段写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅翻转字段；保存失败由父方法处理。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-didwake-closure-wakereconnecttask-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task#closure#closure()#callsite#wakeReconnectTask = Task
完整签名：closure()。起止行：L407–L423；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake()#method#@objc private func didWake()。 语法位置：L407–L423，源码调用点 wakeReconnectTask = Task { @MainActor [weak self] in。 触发条件：系统唤醒通知触发 didWake 后创建 MainActor Task。 捕获值：[weak self]；Task 弱捕获控制器，guard 后强绑定。
功能与设计目的：按序重连所有当前 session，读取快照并恢复 schedule。
输入参数：无显式参数
返回值与错误：Void；取消时提前返回。
实现流程：按序重连所有当前 session，读取快照并恢复 schedule。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake()#method#@objc private func didWake()；被调者 src/macos/Sources/CuktechBle/Session/DeviceSession.swift#DeviceSession.reconnectNow()#method#public func reconnectNow();src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task.closure@let-reconnects-devices-values-compactmap#closure#closure(device)#callsite#let reconnects = devices.values.compactMap;src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#ClockSchedule.resume()#method#func resume()。
状态与副作用：按序重连所有当前 session，读取快照并恢复 schedule。
并发及生命周期：MainActor Task 由 wakeReconnectTask 持有；弱引用经 guard 强绑定，结束或取消后清除句柄。
边界条件：任务取消或 session 身份改变时提前返回/跳过。
算法及性能：设备遍历 O(n)，重连按序异步执行；耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-didwake-closure-wakereconnecttask-task-closure-let-reconnects-devices-values-compactmap-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task.closure@let-reconnects-devices-values-compactmap#closure#closure(device)#callsite#let reconnects = devices.values.compactMap
完整签名：closure(device)。起止行：L409–L411；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task#closure#closure()#callsite#wakeReconnectTask = Task。 语法位置：L409–L411，源码调用点 let reconnects = devices.values.compactMap { device in。 触发条件：唤醒 Task 遍历设备时调用 compactMap。 捕获值：无额外捕获；device 为参数。
功能与设计目的：把设备 session 配对成 task 输入列表。
输入参数：device: TrayDevice
返回值与错误：(TrayDevice, DeviceSession)?；无 session 时 nil。
实现流程：把设备 session 配对成 task 输入列表。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task#closure#closure()#callsite#wakeReconnectTask = Task；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task.closure@let-reconnects-devices-values-compactmap.closure@device-session-map#closure#closure($0)#callsite#device.session.map。
状态与副作用：无共享状态修改；把设备 session 配对成 task 输入列表。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：session=nil 的设备从结果中省略。
算法及性能：单项闭包 O(1)；父集合遍历累计 O(n)，n 为设备数；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-didwake-closure-wakereconnecttask-task-closure-let-reconnects-devices-values-compactmap-closure-device-session-map-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task.closure@let-reconnects-devices-values-compactmap.closure@device-session-map#closure#closure($0)#callsite#device.session.map
完整签名：closure($0)。起止行：L410–L410；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task.closure@let-reconnects-devices-values-compactmap#closure#closure(device)#callsite#let reconnects = devices.values.compactMap。 语法位置：L410–L410，源码调用点 device.session.map { (device, $0) }。 触发条件：compactMap 检查可选 session 时调用 Optional.map。 捕获值：捕获外层 device；session 为参数。
功能与设计目的：将已存在的 session 与所属 device 组成 tuple。
输入参数：$0: DeviceSession?
返回值与错误：(TrayDevice, DeviceSession)。
实现流程：将已存在的 session 与所属 device 组成 tuple。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.didWake().closure@wakereconnecttask-task.closure@let-reconnects-devices-values-compactmap#closure#closure(device)#callsite#let reconnects = devices.values.compactMap；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：无共享状态修改；将已存在的 session 与所属 device 组成 tuple。
并发及生命周期：父方法同步调用的标准库闭包；表达式返回后释放，不跨线程。
边界条件：Optional.map 仅对非 nil session 执行。
算法及性能：单次 Optional 转换 O(1)；运行耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-closure-private-static-let-updatedotimage-nsimage-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.closure@private-static-let-updatedotimage-nsimage#closure#closure()#callsite#private static let updateDotImage: NSImage? =
完整签名：closure()。起止行：L456–L465；访问级别：词法闭包。
父实现体：父实现体：TrayController 静态属性初始化器；当前索引没有独立属性父符号 ID。 语法位置：L456–L465，源码调用点 private static let updateDotImage: NSImage? = {。 触发条件：首次读取静态属性 updateDotImage 时初始化。 捕获值：无捕获值。
功能与设计目的：绘制 9 点红色菜单图标。
输入参数：无显式参数
返回值与错误：NSImage?。
实现流程：绘制 9 点红色菜单图标。
调用关系：直接调用者 父实现体 TrayController；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：绘制 9 点红色菜单图标。
并发及生命周期：静态属性首次访问时初始化一次，随后复用图像值。
边界条件：静态图像初始化失败时返回 nil。
算法及性能：固定数量的 AppKit 图像构造/绘制调用，无动态集合遍历。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-performupdatecheck-automatically-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.performUpdateCheck(automatically:).closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L487–L492；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.performUpdateCheck(automatically:)#method#private func performUpdateCheck(automatically: Bool)。 语法位置：L487–L492，源码调用点 Task { @MainActor [weak self] in。 触发条件：更新检查创建 MainActor Task 后执行。 捕获值：[weak self]；弱捕获控制器；捕获 automatically。
功能与设计目的：请求最新发布信息，结束 checkingUpdate 状态并处理 Outcome。
输入参数：无显式参数
返回值与错误：Void；失败由 Outcome 表示。
实现流程：await UpdateChecker.latestMacRelease；控制器仍存在时清除 checkingUpdate，并调用 afterUpdateCheck。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.performUpdateCheck(automatically:)#method#private func performUpdateCheck(automatically: Bool)；被调者 src/macos/Sources/CuktechTray/About/AboutWindow.swift#UpdateChecker.latestMacRelease()#method#static func latestMacRelease() async -> Outcome;src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.afterUpdateCheck(_:automatically:)#method#private func afterUpdateCheck(_ outcome: UpdateChecker.Outcome, automatically: Bool)。
状态与副作用：请求最新发布信息，结束 checkingUpdate 状态并处理 Outcome。
并发及生命周期：MainActor Task 异步运行；弱捕获 self，句柄未保存；checkingUpdate 控制查询并发。
边界条件：self 已释放时不更新 UI；错误由 Outcome 表示。
算法及性能：闭包调度 O(1)；网络/BLE 操作耗时未量测。
需求及验证证据：父方法需求编号：R-14；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-offerupdate-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.offerUpdate(_:).closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L534–L543；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.offerUpdate(_:)#method#private func offerUpdate(_ release: UpdateChecker.Release)。 语法位置：L534–L543，源码调用点 Task { @MainActor [weak self] in。 触发条件：用户确认安装更新后创建 MainActor Task。 捕获值：[weak self]；弱捕获控制器；捕获 release。
功能与设计目的：下载并安装指定发布版；成功记日志，失败时刷新菜单并显示错误。
输入参数：无显式参数
返回值与错误：Void；安装错误在闭包内捕获。
实现流程：await CukControlUpdater.downloadAndInstall；成功写版本日志；失败时写错误、刷新菜单并弹出错误提示。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.offerUpdate(_:)#method#private func offerUpdate(_ release: UpdateChecker.Release)；被调者 src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#CukControlUpdater.downloadAndInstall(_:)#method#static func downloadAndInstall(_ release: UpdateChecker.Release) async throws;src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.presentAlert(title:text:)#method#private func presentAlert(title: String, text: String);src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.refreshMenuStatus()#method#func refreshMenuStatus()。
状态与副作用：下载并安装指定发布版；成功记日志，失败时刷新菜单并显示错误。
并发及生命周期：MainActor Task 异步运行；弱捕获 self、强捕获 release，句柄未保存。
边界条件：安装错误被 catch；self 释放时跳过日志/提示。
算法及性能：闭包调度 O(1)；网络/BLE 操作耗时未量测。
需求及验证证据：父方法需求编号：R-14；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-togglecheckupdatesonstart-closure-try-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleCheckUpdatesOnStart().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings
完整签名：closure($0)。起止行：L558–L558；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleCheckUpdatesOnStart()#method#@objc private func toggleCheckUpdatesOnStart()。 语法位置：L558–L558，源码调用点 try saveSettings { $0.checkUpdatesOnStart.toggle() }。 触发条件：启动更新检查选项保存时调用。 捕获值：无捕获值；inout AppSettings 为参数。
功能与设计目的：翻转 checkUpdatesOnStart 设置。
输入参数：$0: inout AppSettings
返回值与错误：Void；仅修改 inout AppSettings。
实现流程：通过 saveSettings 翻转 checkUpdatesOnStart；错误由父方法处理。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.toggleCheckUpdatesOnStart()#method#@objc private func toggleCheckUpdatesOnStart()；被调者 src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelController.toggle(relativeTo:)#method#func toggle(relativeTo button: NSStatusBarButton?)。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；翻转 checkUpdatesOnStart 设置。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅翻转字段；保存错误由父方法处理。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpair-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpair#closure#closure()#callsite#panel.model.onPair =
完整签名：closure()。起止行：L618–L618；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L618–L618，源码调用点 panel.model.onPair = { [weak self] in self?.runWizard() }。 触发条件：PanelModel.onPair 面板动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 runWizard。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 runWizard。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.runWizard()#method#@objc private func runWizard()。
状态与副作用：转调 runWizard。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不打开向导。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onadddevice-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onadddevice#closure#closure()#callsite#panel.model.onAddDevice =
完整签名：closure()。起止行：L619–L619；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L619–L619，源码调用点 panel.model.onAddDevice = { [weak self] in self?.addDevice() }。 触发条件：PanelModel.onAddDevice 面板动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 addDevice。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 addDevice。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.addDevice()#method#@objc private func addDevice()。
状态与副作用：转调 addDevice。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不添加设备。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onselectdevice-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onselectdevice#closure#closure($0)#callsite#panel.model.onSelectDevice =
完整签名：closure($0)。起止行：L620–L620；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L620–L620，源码调用点 panel.model.onSelectDevice = { [weak self] in self?.selectDevice($0) }。 触发条件：PanelModel.onSelectDevice 面板动作触发。 捕获值：[weak self]；弱捕获控制器；id 为参数。
功能与设计目的：把 id 转交 selectDevice。
输入参数：id: String
返回值与错误：Void；self 已释放时跳过。
实现流程：把 id 转交 selectDevice。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:)#method#func selectDevice(_ id: String)。
状态与副作用：把 id 转交 selectDevice。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不选择设备。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ontoggledevice-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-ontoggledevice#closure#closure()#callsite#panel.model.onToggleDevice =
完整签名：closure()。起止行：L621–L621；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L621–L621，源码调用点 panel.model.onToggleDevice = { [weak self] in self?.toggleActiveDevice() }。 触发条件：PanelModel.onToggleDevice 面板动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 toggleActiveDevice。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 toggleActiveDevice。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.toggleActiveDevice()#method#func toggleActiveDevice()。
状态与副作用：转调 toggleActiveDevice。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不切换设备。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onrenamedevice-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onrenamedevice#closure#closure()#callsite#panel.model.onRenameDevice =
完整签名：closure()。起止行：L622–L622；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L622–L622，源码调用点 panel.model.onRenameDevice = { [weak self] in self?.renameActiveDevice() }。 触发条件：PanelModel.onRenameDevice 面板动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 renameActiveDevice。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 renameActiveDevice。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.renameActiveDevice()#method#@objc func renameActiveDevice()。
状态与副作用：转调 renameActiveDevice。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不改名。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onforgetdevice-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onforgetdevice#closure#closure()#callsite#panel.model.onForgetDevice =
完整签名：closure()。起止行：L623–L623；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L623–L623，源码调用点 panel.model.onForgetDevice = { [weak self] in self?.forgetActiveDevice() }。 触发条件：PanelModel.onForgetDevice 面板动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 forgetActiveDevice。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 forgetActiveDevice。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice()#method#@objc func forgetActiveDevice()。
状态与副作用：转调 forgetActiveDevice。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不忘记设备。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onreconnect-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onreconnect#closure#closure()#callsite#panel.model.onReconnect =
完整签名：closure()。起止行：L624–L624；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L624–L624，源码调用点 panel.model.onReconnect = { [weak self] in self?.reconnect() }。 触发条件：PanelModel.onReconnect 面板动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 reconnect。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 reconnect。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：转调 reconnect。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不重连。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onquit-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onquit#closure#closure()#callsite#panel.model.onQuit =
完整签名：closure()。起止行：L625–L625；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L625–L625，源码调用点 panel.model.onQuit = { NSApp.terminate(nil) }。 触发条件：PanelModel.onQuit 面板动作触发。 捕获值：无捕获值。
功能与设计目的：请求 NSApp 退出。
输入参数：无显式参数
返回值与错误：Void；请求 NSApp 退出。
实现流程：请求 NSApp 退出。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：请求 NSApp 退出。
并发及生命周期：PanelModel 回调由面板交互触发；无捕获值，调用退出 API。
边界条件：调用即请求退出。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onsetport-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onsetport#closure#closure(index, on)#callsite#panel.model.onSetPort =
完整签名：closure(index, on)。起止行：L626–L626；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L626–L626，源码调用点 panel.model.onSetPort = { [weak self] index, on in self?.setPort(index, on) }。 触发条件：PanelModel.onSetPort 端口动作触发。 捕获值：[weak self]；弱捕获控制器；index、on 为参数。
功能与设计目的：把 index/on 转交 setPort。
输入参数：index: Int；on: Bool
返回值与错误：Void；self 已释放时跳过。
实现流程：把 index/on 转交 setPort。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：把 index/on 转交 setPort。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不控制端口。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onsetscene-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onsetscene#closure#closure(mode)#callsite#panel.model.onSetScene =
完整签名：closure(mode)。起止行：L627–L627；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L627–L627，源码调用点 panel.model.onSetScene = { [weak self] mode in self?.setScene(mode) }。 触发条件：PanelModel.onSetScene 场景动作触发。 捕获值：[weak self]；弱捕获控制器；mode 为参数。
功能与设计目的：把 mode 转交 setScene。
输入参数：mode: Int
返回值与错误：Void；self 已释放时跳过。
实现流程：把 mode 转交 setScene。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：把 mode 转交 setScene。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不设置场景。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-oncapturereportorderchanged-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-oncapturereportorderchanged#closure#closure(order)#callsite#panel.model.onCaptureReportOrderChanged =
完整签名：closure(order)。起止行：L632–L640；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L632–L640，源码调用点 panel.model.onCaptureReportOrderChanged = { [weak self] order in。 触发条件：PanelModel.onCaptureReportOrderChanged 排序动作触发。 捕获值：[weak self]；弱捕获控制器；order 为参数。
功能与设计目的：保存 captureReportOrder；失败时复原并显示错误。
输入参数：order: [String]
返回值与错误：Void；保存错误在闭包内捕获并写入 model.error。
实现流程：保存 captureReportOrder；失败时复原并显示错误。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-oncapturereportorderchanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings。
状态与副作用：保存 captureReportOrder；失败时复原并显示错误。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 释放时跳过；保存失败时排序回滚并设置错误。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-oncapturereportorderchanged-closure-try-self-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-oncapturereportorderchanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings
完整签名：closure($0)。起止行：L635–L635；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-oncapturereportorderchanged#closure#closure(order)#callsite#panel.model.onCaptureReportOrderChanged =。 语法位置：L635–L635，源码调用点 try self.saveSettings { $0.captureReportOrder = order }。 触发条件：saveSettings 同步调用 inout 修改闭包。 捕获值：捕获外层 order；不捕获 self。
功能与设计目的：将报告排列写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；仅修改 inout AppSettings。
实现流程：将报告排列写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-oncapturereportorderchanged#closure#closure(order)#callsite#panel.model.onCaptureReportOrderChanged =；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将报告排列写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅修改临时配置副本。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ondevicepresentationchanged-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-ondevicepresentationchanged#closure#closure(classic)#callsite#panel.model.onDevicePresentationChanged =
完整签名：closure(classic)。起止行：L641–L649；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L641–L649，源码调用点 panel.model.onDevicePresentationChanged = { [weak self] classic in。 触发条件：PanelModel.onDevicePresentationChanged 展示选项动作触发。 捕获值：[weak self]；弱捕获控制器；classic 为参数。
功能与设计目的：保存 classicDeviceView；失败时复原并显示错误。
输入参数：classic: Bool
返回值与错误：Void；保存错误在闭包内捕获并回滚 model 值。
实现流程：保存 classicDeviceView；失败时复原并显示错误。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-ondevicepresentationchanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings。
状态与副作用：保存 classicDeviceView；失败时复原并显示错误。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：保存失败时展示选项回滚并设置错误。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-ondevicepresentationchanged-closure-try-self-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-ondevicepresentationchanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings
完整签名：closure($0)。起止行：L644–L644；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-ondevicepresentationchanged#closure#closure(classic)#callsite#panel.model.onDevicePresentationChanged =。 语法位置：L644–L644，源码调用点 try self.saveSettings { $0.classicDeviceView = classic }。 触发条件：saveSettings 同步调用 inout 修改闭包。 捕获值：捕获外层 classic；不捕获 self。
功能与设计目的：将平面展示选择写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；仅修改 inout AppSettings。
实现流程：将平面展示选择写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-ondevicepresentationchanged#closure#closure(classic)#callsite#panel.model.onDevicePresentationChanged =；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将平面展示选择写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅修改临时配置副本。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onchartsecondschanged-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onchartsecondschanged#closure#closure(sec)#callsite#panel.model.onChartSecondsChanged =
完整签名：closure(sec)。起止行：L652–L662；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L652–L662，源码调用点 panel.model.onChartSecondsChanged = { [weak self] sec in。 触发条件：PanelModel.onChartSecondsChanged 曲线时长动作触发。 捕获值：[weak self]；弱捕获控制器；sec 为参数。
功能与设计目的：保存曲线时长；失败时复原并记日志。
输入参数：sec: Int
返回值与错误：Void；保存错误在闭包内捕获并回滚 model 值。
实现流程：保存曲线时长；失败时复原并记日志。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onchartsecondschanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings。
状态与副作用：保存曲线时长；失败时复原并记日志。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：保存失败时曲线时长回滚并记录错误；成功才记日志。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onchartsecondschanged-closure-try-self-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onchartsecondschanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings
完整签名：closure($0)。起止行：L655–L655；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onchartsecondschanged#closure#closure(sec)#callsite#panel.model.onChartSecondsChanged =。 语法位置：L655–L655，源码调用点 try self.saveSettings { $0.chartSeconds = sec }。 触发条件：saveSettings 同步调用 inout 修改闭包。 捕获值：捕获外层 sec；不捕获 self。
功能与设计目的：将 chartSeconds 写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；仅修改 inout AppSettings。
实现流程：将 chartSeconds 写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onchartsecondschanged#closure#closure(sec)#callsite#panel.model.onChartSecondsChanged =；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将 chartSeconds 写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅修改临时配置副本。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onshowabout-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onshowabout#closure#closure()#callsite#panel.model.onShowAbout =
完整签名：closure()。起止行：L666–L669；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L666–L669，源码调用点 panel.model.onShowAbout = { [weak self] in。 触发条件：PanelModel.onShowAbout 关于动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：先关 panel，再显示 About。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：先关 panel，再显示 About。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：先关 panel，再显示 About。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：即使 self 为 nil，AboutController.shared.show() 仍执行。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onshowsettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onshowsettings#closure#closure()#callsite#panel.model.onShowSettings =
完整签名：closure()。起止行：L671–L671；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L671–L671，源码调用点 panel.model.onShowSettings = { [weak self] in self?.showSettings() }。 触发条件：PanelModel.onShowSettings 设置动作触发。 捕获值：[weak self]；弱捕获控制器。
功能与设计目的：转调 showSettings。
输入参数：无显式参数
返回值与错误：Void；self 已释放时跳过。
实现流程：转调 showSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.showSettings()#method#@objc private func showSettings()。
状态与副作用：转调 showSettings。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不打开设置。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpollintervalchanged-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged#closure#closure(v)#callsite#panel.model.onPollIntervalChanged =
完整签名：closure(v)。起止行：L673–L686；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L673–L686，源码调用点 panel.model.onPollIntervalChanged = { [weak self] v in。 触发条件：PanelModel.onPollIntervalChanged 轮询间隔动作触发。 捕获值：[weak self]；弱捕获控制器；v 为参数。
功能与设计目的：保存 pollInterval，并向每个 DeviceSession 推送新间隔。
输入参数：v: Double
返回值与错误：Void；保存错误在闭包内捕获并回滚 model 值。
实现流程：保存 pollInterval，并向每个 DeviceSession 推送新间隔。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged.closure@if-let-s-device-session-task#closure#closure()#callsite#if let s = device.session { Task;src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings。
状态与副作用：保存 pollInterval，并向每个 DeviceSession 推送新间隔。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：保存失败时回滚并返回；成功才遍历 session。
算法及性能：设备遍历 O(n)，每个现存 session 创建一个 Task；耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpollintervalchanged-closure-try-self-savesettings-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged.closure@try-self-savesettings#closure#closure($0)#callsite#try self.saveSettings
完整签名：closure($0)。起止行：L676–L676；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged#closure#closure(v)#callsite#panel.model.onPollIntervalChanged =。 语法位置：L676–L676，源码调用点 try self.saveSettings { $0.pollInterval = v }。 触发条件：saveSettings 同步调用 inout 修改闭包。 捕获值：捕获外层 v；不捕获 self。
功能与设计目的：将 pollInterval 写入 AppSettings。
输入参数：$0: inout AppSettings
返回值与错误：Void；仅修改 inout AppSettings。
实现流程：将 pollInterval 写入 AppSettings。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged#closure#closure(v)#callsite#panel.model.onPollIntervalChanged =；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：只修改 saveSettings 的临时 AppSettings 副本；将 pollInterval 写入 AppSettings。
并发及生命周期：同步 inout 修改器，不逃逸；调用返回后闭包释放。
边界条件：仅修改临时配置副本。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onpollintervalchanged-closure-if-let-s-device-session-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged.closure@if-let-s-device-session-task#closure#closure()#callsite#if let s = device.session { Task
完整签名：closure()。起止行：L684–L684；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged#closure#closure(v)#callsite#panel.model.onPollIntervalChanged =。 语法位置：L684–L684，源码调用点 if let s = device.session { Task { await s.setPollInterval(v) } }。 触发条件：遍历设备时 session 非 nil 才创建 Task。 捕获值：强捕获 session s 与 v 至调用完成。
功能与设计目的：为各 session 建 Task 并设置轮询间隔。
输入参数：无显式参数
返回值与错误：Void；无 session 时不创建 Task。
实现流程：为各 session 建 Task 并设置轮询间隔。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onpollintervalchanged#closure#closure(v)#callsite#panel.model.onPollIntervalChanged =；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：为各 session 建 Task 并设置轮询间隔。
并发及生命周期：非结构化 Task 异步运行；session 强捕获至 BLE 操作完成，句柄未保存。
边界条件：session=nil 时不创建 Task。
算法及性能：每个非 nil session 创建一次 Task；父循环 O(n)。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstartcapture-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onstartcapture#closure#closure(port)#callsite#panel.model.onStartCapture =
完整签名：closure(port)。起止行：L688–L688；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L688–L688，源码调用点 panel.model.onStartCapture = { [weak self] port in self?.startCapture(port) }。 触发条件：PanelModel.onStartCapture 采集动作触发。 捕获值：[weak self]；弱捕获控制器；port 为参数。
功能与设计目的：把 port 转交 startCapture。
输入参数：port: Int
返回值与错误：Void；self 已释放时跳过。
实现流程：把 port 转交 startCapture。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：把 port 转交 startCapture。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：self 已释放时不开始采集。
算法及性能：闭包体为 O(1) 转发或字段修改；被调工作成本由对应实现决定，未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstopcapture-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onstopcapture#closure#closure()#callsite#panel.model.onStopCapture =
完整签名：closure()。起止行：L689–L692；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()。 语法位置：L689–L692，源码调用点 panel.model.onStopCapture = { [weak self] in。 触发条件：PanelModel.onStopCapture 停止动作触发。 捕获值：[weak self]；弱捕获控制器；session 在 Task 中强捕获。
功能与设计目的：取得活动 session 并异步 stopCapture。
输入参数：无显式参数
返回值与错误：Void；无活动 session 时提前返回。
实现流程：取得活动 session 并异步 stopCapture。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel()#method#private func wirePanel()；被调者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onstopcapture.closure@task#closure#closure()#callsite#Task。
状态与副作用：取得活动 session 并异步 stopCapture。
并发及生命周期：由所属对象持有为回调；显式弱捕获 self，不延长 TrayController 生命周期。
边界条件：活动设备无 session 时返回。
算法及性能：闭包调度 O(1)；网络/BLE 操作耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。

<a id="sym-traycontroller-traycontroller-wirepanel-closure-panel-model-onstopcapture-closure-task-closure-sig1"></a>
Symbol_ID: src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onstopcapture.closure@task#closure#closure()#callsite#Task
完整签名：closure()。起止行：L691–L691；访问级别：词法闭包。
父实现体：父实现体 Symbol_ID：src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onstopcapture#closure#closure()#callsite#panel.model.onStopCapture =。 语法位置：L691–L691，源码调用点 Task { await s.stopCapture() }。 触发条件：外层回调取得 session 后创建 Task。 捕获值：强捕获 session s 至 stopCapture 完成。
功能与设计目的：调用 DeviceSession.stopCapture。
输入参数：无显式参数
返回值与错误：Void；await stopCapture 完成。
实现流程：调用 DeviceSession.stopCapture。
调用关系：直接调用者 src/macos/Sources/CuktechTray/App/TrayController.swift#TrayController.wirePanel().closure@panel-model-onstopcapture#closure#closure()#callsite#panel.model.onStopCapture =；被调者 未在 CSV 记录，按闭包体源码读取。
状态与副作用：调用 DeviceSession.stopCapture。
并发及生命周期：非结构化 Task 异步运行；session 强捕获至 BLE 操作完成，句柄未保存。
边界条件：Task 强持 session 直至异步调用完成。
算法及性能：闭包调度 O(1)；网络/BLE 操作耗时未量测。
需求及验证证据：父实现体未映射唯一需求编号；未找到该闭包的直接测试；未验证：本轮未执行测试或构建。


