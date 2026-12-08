# TrayDevices.swift 实现说明

源码：src/macos/Sources/CuktechTray/Devices/TrayDevices.swift；源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。

本页覆盖 52 个当前索引实现体。
## 文件职责与设备状态流

TrayDevice 持有每台设备的 session、连接/退役 Task、快照、PowerHistory 和采集状态。TrayController 扩展负责资料持久化、启动/停止、快照分发、命令控制和采集生命周期。DeviceSession 回调通过弱引用、主队列切换及 session 身份校验后更新控制器；采集结果补入设备资料后交给 PanelModel 保存。

## 实现体

<a id="sym-traydevices-devicechoice-id-getter-sig1"></a>
### <code>DeviceChoice.id</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#DeviceChoice.id#getter#var id: String { get }
完整签名：<code>var id: String { get }</code>；起止行：8–8；访问级别：internal；所属类型/上下文：DeviceChoice。
功能与设计目的：以 DeviceProfile.id 作为菜单项身份。
输入参数：无显式参数；读取实例状态。
返回值与错误：String；不抛错。
实现流程：源码 L8–L8 顺序：<code>var id: String { profile.id }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 读取 profile.id，不分配额外对象。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-devicechoice-status-getter-sig1"></a>
### <code>DeviceChoice.status</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#DeviceChoice.status#getter#var status: String { get }
完整签名：<code>var status: String { get }</code>；起止行：9–9；访问级别：internal；所属类型/上下文：DeviceChoice。
功能与设计目的：按 connected 优先、再看 profile.enabled 生成连接状态文案。
输入参数：无显式参数；读取实例状态。
返回值与错误：String；不抛错。
实现流程：源码 L9–L9 顺序：<code>var status: String { connected ? &quot;已连接&quot; : profile.enabled ? &quot;未连接&quot; : &quot;已停用&quot; }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 条件分支与字符串常量选择；字符串创建成本未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traydevice-init-initializer-sig1"></a>
### <code>TrayDevice.init(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayDevice.init(_:)#initializer#init(_ profile: DeviceProfile)
完整签名：<code>init(_ profile: DeviceProfile)</code>；起止行：27–27；访问级别：internal；所属类型/上下文：TrayDevice。
功能与设计目的：以 profile 初始化单台设备的运行时容器。
输入参数：_ profile: DeviceProfile
返回值与错误：初始化所属类型；不抛错。
实现流程：源码 L27–L27 顺序：<code>init(_ profile: DeviceProfile) { self.profile = profile }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：init(_ profile: DeviceProfile) { self.profile = profile }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 将 profile 存入运行时容器。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-activedevice-getter-sig1"></a>
### <code>TrayController.activeDevice</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.activeDevice#getter#var activeDevice: TrayDevice? { get }
完整签名：<code>var activeDevice: TrayDevice? { get }</code>；起止行：31–31；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：用 selectedDevice 从 devices 中查找当前活动设备。
输入参数：无显式参数；读取实例状态。
返回值与错误：TrayDevice?；不抛错。
实现流程：源码 L31–L31 顺序：<code>var activeDevice: TrayDevice? { settings.selectedDevice.flatMap { devices[$0] } }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：字典平均 O(1) 查找；无结果时返回 nil。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-activedevice-closure-var-activedevice-traydevice-settings-selecteddevice-flatmap-closure-sig1"></a>
### <code>TrayController.activeDevice.closure@var-activedevice-traydevice-settings-selecteddevice-flatmap</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.activeDevice.closure@var-activedevice-traydevice-settings-selecteddevice-flatmap#closure#closure($0)#callsite#var activeDevice: TrayDevice? { settings.selectedDevice.flatMap
完整签名：<code>closure($0)</code>；起止行：31–31；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：将 selectedDevice 映射为 devices 中的运行时设备；ID 不存在时返回 nil。
输入参数：$0
返回值与错误：TrayDevice?；字典未命中返回 nil；不抛错。
实现流程：源码 L31–L31 顺序：<code>var activeDevice: TrayDevice? { settings.selectedDevice.flatMap { devices[$0] } }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Optional.flatMap 同步执行闭包。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步计算属性访问；读取控制器设置与设备字典，不创建任务。
边界条件：源码范围无独立条件分支。
算法及性能：字典平均 O(1) 查找；不分配集合。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.activeDevice；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.activeDevice#getter#var activeDevice: TrayDevice? { get }</code>。
语法位置：var activeDevice: TrayDevice? { settings.selectedDevice.flatMap；源码定位 L31–L31。
触发条件：求值 activeDevice 计算属性时同步执行。
捕获值：隐式读取 self.settings.selectedDevice 与 self.devices；闭包参数为所选 ID。
输入输出与状态变化：输入 selectedDevice 的字符串 ID；输出对应 TrayDevice?；无状态写入。

<a id="sym-traydevices-traycontroller-savesettings-method-sig1"></a>
### <code>TrayController.saveSettings(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.saveSettings(_:)#method#func saveSettings(_ change: (inout AppSettings) -> Void) throws
完整签名：<code>func saveSettings(_ change: (inout AppSettings) -&gt; Void) throws</code>；起止行：33–38；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：复制 settings、执行变更闭包并先写盘，成功后替换控制器状态。
输入参数：_ change: (inout AppSettings) -> Void
返回值与错误：Void；`updated.save()` 的错误向调用者抛出；仅写盘成功后才替换 `settings`。
实现流程：源码 L33–L38 顺序：<code>func saveSettings(_ change: (inout AppSettings) -&gt; Void) throws {；var updated = settings；change(&amp;updated)；try updated.save()；settings = updated</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：var updated = settings；try updated.save()；settings = updated
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：复制值设置后序列化并写盘；时间与临时内存随设置文件大小变化，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-loaddevices-method-sig1"></a>
### <code>TrayController.loadDevices()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.loadDevices()#method#func loadDevices()
完整签名：<code>func loadDevices()</code>；起止行：40–48；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：从保存资料创建运行时设备并启动设备，确保默认选择后刷新面板。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L40–L48 顺序：<code>func loadDevices() {；for profile in settings.devices {；let device = TrayDevice(profile)；…；if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }；showSelection()</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let device = TrayDevice(profile)；devices[profile.id] = device；if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：for profile in settings.devices {；if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }
算法及性能：O(n) 遍历已保存设备；每项启动连接 Task，BLE 建连耗时未量测。
需求及验证证据：需求编号 R-04；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-selectdevice-method-sig1"></a>
### <code>TrayController.selectDevice(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:)#method#func selectDevice(_ id: String)
完整签名：<code>func selectDevice(_ id: String)</code>；起止行：50–58；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：验证目标存在且非当前选择，持久化所选 ID 后刷新展示。
输入参数：_ id: String
返回值与错误：Void；不抛错。
实现流程：源码 L50–L58 顺序：<code>func selectDevice(_ id: String) {；guard devices[id] != nil, settings.selectedDevice != id else { return }；do {；…；} catch {；panel.model.error = &quot;保存选定设备失败：\(error.localizedDescription)&quot;</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:).closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：try saveSettings { $0.selectedDevice = id }；panel.model.error = &quot;保存选定设备失败：\(error.localizedDescription)&quot;
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard devices[id] != nil, settings.selectedDevice != id else { return }
算法及性能：字典平均 O(1) 查找并写设置；磁盘保存耗时未量测。
需求及验证证据：需求编号 R-04；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-selectdevice-closure-try-savesettings-closure-sig1"></a>
### <code>TrayController.selectDevice(_:).closure@try-savesettings</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:).closure@try-savesettings#closure#closure($0)#callsite#try saveSettings
完整签名：<code>closure($0)</code>；起止行：53–53；访问级别：internal；所属类型/上下文：TrayController.selectDevice(_:)。
功能与设计目的：把 selectedDevice 更新为调用者选定的设备 ID。
输入参数：$0
返回值与错误：Void；闭包不抛错，磁盘保存错误由外层 selectDevice 捕获。
实现流程：源码 L53–L53 顺序：<code>try saveSettings { $0.selectedDevice = id }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:)#method#func selectDevice(_ id: String)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：TrayController.saveSettings 同步调用变更闭包。
状态与副作用：源码可见写入/调用：try saveSettings { $0.selectedDevice = id }
并发及生命周期：由 saveSettings 同步调用；只改待保存的 AppSettings 副本。
边界条件：源码范围无独立条件分支。
算法及性能：单个设置/设备命令编排为 O(1)；磁盘或 BLE 延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.selectDevice(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:)#method#func selectDevice(_ id: String)</code>。
语法位置：try saveSettings；源码定位 L53–L53。
触发条件：selectDevice 调用 saveSettings 时执行。
捕获值：捕获 id；inout 参数为 updated AppSettings。
输入输出与状态变化：写入 updated.selectedDevice=id；之后 saveSettings 写盘成功才替换控制器设置。

<a id="sym-traydevices-traycontroller-toggleactivedevice-method-sig1"></a>
### <code>TrayController.toggleActiveDevice()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.toggleActiveDevice()#method#func toggleActiveDevice()
完整签名：<code>func toggleActiveDevice()</code>；起止行：60–72；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：切换 profile.enabled，持久化后启动或停止会话。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L60–L72 顺序：<code>func toggleActiveDevice() {；guard let device = activeDevice else { return }；var profile = device.profile；…；} catch {；panel.model.error = &quot;保存设备状态失败：\(error.localizedDescription)&quot;</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let device = activeDevice else { return }；var profile = device.profile；device.profile = profile
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let device = activeDevice else { return }；if profile.enabled { boot(device) } else { stop(device) }
算法及性能：O(1) 修改单个 profile 并派发连接或停止；设备连接耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-renameactivedevice-method-sig1"></a>
### <code>TrayController.renameActiveDevice()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.renameActiveDevice()#method#@objc func renameActiveDevice()
完整签名：<code>@objc func renameActiveDevice()</code>；起止行：74–97；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：弹出 NSAlert 收集名称，裁剪首尾空白并保存。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L74–L97 顺序：<code>@objc func renameActiveDevice() {；guard let device = activeDevice else { return }；panel.close()；…；} catch {；panel.model.error = &quot;保存设备名称失败：\(error.localizedDescription)&quot;</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.updateSettingsConnection(_:)#method#private func updateSettingsConnection(_ device: TrayDevice)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let device = activeDevice else { return }；let alert = NSAlert()；alert.messageText = &quot;改名 · \(device.profile.shortLabel)&quot;
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let device = activeDevice else { return }；guard alert.runModal() == .alertFirstButtonReturn else { return }
算法及性能：单个字符串处理和设置写入；对话框等待及磁盘耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-forgetactivedevice-method-sig1"></a>
### <code>TrayController.forgetActiveDevice()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice()#method#@objc func forgetActiveDevice()
完整签名：<code>@objc func forgetActiveDevice()</code>；起止行：99–128；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：确认后删除设备及规则；空设备列表时清旧版凭据；停止会话并刷新选择。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：弹出确认；保存时移除设备、时钟规则和必要的旧版凭据；调用 schedule/settings 清理；停止会话、删除运行字典项并刷新。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let device = activeDevice else { return }；let id = device.profile.id；let alert = NSAlert()
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let device = activeDevice else { return }；guard alert.runModal() == .alertSecondButtonReturn else { return }；if $0.devices.isEmpty {
算法及性能：removeAll 遍历设备及定时规则，O(n+m)；设置写盘和会话停止耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-sig1"></a>
### <code>TrayController.forgetActiveDevice().closure@try-savesettings</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings
完整签名：<code>closure($0)</code>；起止行：110–119；访问级别：internal；所属类型/上下文：TrayController.forgetActiveDevice()。
功能与设计目的：从本机设置中移除目标设备及其定时规则，并选择剩余设备；设备列表为空时清空本机配对字段。
输入参数：$0
返回值与错误：Void；闭包不抛错，saveSettings 的磁盘错误由 forgetActiveDevice 捕获。
实现流程：源码 L110–L119 顺序：<code>try saveSettings {；$0.devices.removeAll { $0.id == id }；$0.clockRules.removeAll { $0.device == id }；…；$0.tokenHex = &quot;&quot;；$0.peripheralId = nil</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice()#method#@objc func forgetActiveDevice()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings.closure@0-clockrules-removeall#closure#closure($0)#callsite#$0.clockRules.removeAll</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings.closure@0-devices-removeall#closure#closure($0)#callsite#$0.devices.removeAll</code>；框架动态调用：TrayController.saveSettings 同步调用变更闭包。
状态与副作用：源码可见写入/调用：$0.devices.removeAll { $0.id == id }；$0.clockRules.removeAll { $0.device == id }；$0.selectedDevice = $0.devices.first?.id
并发及生命周期：同步修改 saveSettings 创建的设置副本。
边界条件：if $0.devices.isEmpty {
算法及性能：单个设置/设备命令编排为 O(1)；磁盘或 BLE 延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.forgetActiveDevice()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice()#method#@objc func forgetActiveDevice()</code>。
语法位置：try saveSettings；源码定位 L110–L119。
触发条件：用户确认“忘记”后，forgetActiveDevice 调用 saveSettings 时执行。
捕获值：捕获目标 id；inout 参数为 updated AppSettings。
输入输出与状态变化：移除设备、匹配的 clockRules 并更新 selectedDevice；无设备时清 mac、tokenHex、peripheralId。

<a id="sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-0-devices-removeall-closure-sig1"></a>
### <code>TrayController.forgetActiveDevice().closure@try-savesettings.closure@0-devices-removeall</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings.closure@0-devices-removeall#closure#closure($0)#callsite#$0.devices.removeAll
完整签名：<code>closure($0)</code>；起止行：111–111；访问级别：internal；所属类型/上下文：TrayController.forgetActiveDevice().closure@try-savesettings。
功能与设计目的：筛除 profile.id 等于待忘记设备 ID 的设备记录。
输入参数：$0
返回值与错误：Bool；removeAll 使用该谓词决定是否删除当前元素；不抛错。
实现流程：源码 L111–L111 顺序：<code>$0.devices.removeAll { $0.id == id }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Array.removeAll 同步调用谓词。
状态与副作用：源码可见写入/调用：$0.devices.removeAll { $0.id == id }
并发及生命周期：同步执行于数组变更中。
边界条件：源码范围无独立条件分支。
算法及性能：单次谓词 O(1)；父级 removeAll/firstIndex/first(where:) 线性扫描，O(n)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.forgetActiveDevice().closure@try-savesettings；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>。
语法位置：$0.devices.removeAll；源码定位 L111–L111。
触发条件：forgetActiveDevice 的 saveSettings 闭包调用 devices.removeAll 时逐项执行。
捕获值：捕获 id；$0 为当前 DeviceProfile。
输入输出与状态变化：比较 $0.id 与 id；匹配返回 true 并移除该元素。

<a id="sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-0-clockrules-removeall-closure-sig1"></a>
### <code>TrayController.forgetActiveDevice().closure@try-savesettings.closure@0-clockrules-removeall</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings.closure@0-clockrules-removeall#closure#closure($0)#callsite#$0.clockRules.removeAll
完整签名：<code>closure($0)</code>；起止行：112–112；访问级别：internal；所属类型/上下文：TrayController.forgetActiveDevice().closure@try-savesettings。
功能与设计目的：筛除归属待忘记设备的 Mac 定时规则。
输入参数：$0
返回值与错误：Bool；removeAll 使用该谓词决定是否删除当前元素；不抛错。
实现流程：源码 L112–L112 顺序：<code>$0.clockRules.removeAll { $0.device == id }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Array.removeAll 同步调用谓词。
状态与副作用：源码可见写入/调用：$0.clockRules.removeAll { $0.device == id }
并发及生命周期：同步执行于数组变更中。
边界条件：源码范围无独立条件分支。
算法及性能：单次谓词 O(1)；父级 removeAll/firstIndex/first(where:) 线性扫描，O(n)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.forgetActiveDevice().closure@try-savesettings；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice().closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>。
语法位置：$0.clockRules.removeAll；源码定位 L112–L112。
触发条件：forgetActiveDevice 的 saveSettings 闭包调用 clockRules.removeAll 时逐项执行。
捕获值：捕获 id；$0 为当前时钟规则。
输入输出与状态变化：比较 $0.device 与 id；匹配返回 true 并移除该规则。

<a id="sym-traydevices-traycontroller-showwizardifneeded-method-sig1"></a>
### <code>TrayController.showWizardIfNeeded()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizardIfNeeded()#method#func showWizardIfNeeded()
完整签名：<code>func showWizardIfNeeded()</code>；起止行：130–132；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：无配置设备时启动新增配对向导。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L130–L132 顺序：<code>func showWizardIfNeeded() {；if settings.devices.isEmpty { showWizard(for: nil) }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if settings.devices.isEmpty { showWizard(for: nil) }
算法及性能：O(1) 检查设备数组是否为空。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-showwizard-for-method-sig1"></a>
### <code>TrayController.showWizard(for:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)
完整签名：<code>func showWizard(for target: TrayDevice?)</code>；起止行：134–153；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：展示配对窗口；完成回调保留已有启用/名称/peripheralId 后替换资料并重启。
输入参数：for target: TrayDevice?
返回值与错误：Void；不抛错。
实现流程：源码 L134–L153 顺序：<code>func showWizard(for target: TrayDevice?) {；let profile = target?.profile；WizardController.show(target: profile) { [weak self] incoming in；…；self.boot(device)；self.showSelection()</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizardIfNeeded()#method#func showWizardIfNeeded()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:).closure@wizardcontroller-show-target-profile#closure#closure(incoming)#callsite#WizardController.show(target: profile)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>；<code>src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#WizardController.show(target:onDone:)#method#static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt; Void)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let profile = target?.profile；let existing = self.devices[incoming.id]；var updated = incoming
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let self else { return }；if let existing {
算法及性能：字典平均 O(1) 找现有设备；后续设置持久化与会话重启耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-showwizard-for-closure-wizardcontroller-show-target-profile-closure-sig1"></a>
### <code>TrayController.showWizard(for:).closure@wizardcontroller-show-target-profile</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:).closure@wizardcontroller-show-target-profile#closure#closure(incoming)#callsite#WizardController.show(target: profile)
完整签名：<code>closure(incoming)</code>；起止行：136–152；访问级别：internal；所属类型/上下文：TrayController.showWizard(for:)。
功能与设计目的：接收配对完成的 DeviceProfile；已有设备保留本机名称、启用状态和已绑定外设，再持久化并重启对应运行设备。
输入参数：incoming
返回值与错误：Void；storeProfile 失败时抛错，由 WizardModel.finish 捕获并显示错误。
实现流程：源码 L136–L152 顺序：<code>WizardController.show(target: profile) { [weak self] incoming in；guard let self else { return }；let existing = self.devices[incoming.id]；…；self.boot(device)；self.showSelection()</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：WizardController 在配对完成时调用 onDone。
状态与副作用：源码可见写入/调用：let existing = self.devices[incoming.id]；var updated = incoming；updated.enabled = existing.profile.enabled
并发及生命周期：由 WizardController 的完成回调调用；回调内部同步更新设备字典并启动连接。
边界条件：guard let self else { return }；if let existing {
算法及性能：单个设置/设备命令编排为 O(1)；磁盘或 BLE 延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.showWizard(for:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>。
语法位置：WizardController.show(target: profile)；源码定位 L136–L152。
触发条件：配对或重新配对流程调用 onDone 时执行。
捕获值：弱捕获 self；捕获 profile；参数 incoming；在回调内读取已有设备。
输入输出与状态变化：保留已有本机字段，写入新凭据，停止旧会话，更新字典，boot 后刷新设备选择。

<a id="sym-traydevices-traycontroller-storeprofile-select-method-sig1"></a>
### <code>TrayController.storeProfile(_:select:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws
完整签名：<code>private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>；起止行：155–164；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：按设备 ID 更新或追加 profile，并按需更新 selectedDevice。
输入参数：_ profile: DeviceProfile, select: Bool
返回值与错误：Void；throws 错误由调用者处理。
实现流程：源码 L155–L164 顺序：<code>private func storeProfile(_ profile: DeviceProfile, select: Bool) throws {；try saveSettings {；if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；…；$0.devices.append(profile)；if select { $0.selectedDevice = profile.id }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.renameActiveDevice()#method#@objc func renameActiveDevice()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.toggleActiveDevice()#method#func toggleActiveDevice()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:).closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；$0.devices[index] = profile；$0.devices.append(profile)
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；if select { $0.selectedDevice = profile.id }
算法及性能：firstIndex 遍历设备数组，O(n)；设置保存耗时未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-storeprofile-select-closure-try-savesettings-closure-sig1"></a>
### <code>TrayController.storeProfile(_:select:).closure@try-savesettings</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:).closure@try-savesettings#closure#closure($0)#callsite#try saveSettings
完整签名：<code>closure($0)</code>；起止行：156–163；访问级别：private；所属类型/上下文：TrayController.storeProfile(_:select:)。
功能与设计目的：用 profile.id 替换既有资料或追加新资料；select 为 true 时同时选择该设备。
输入参数：$0
返回值与错误：Void；闭包不抛错，saveSettings 的写盘错误由调用者处理。
实现流程：源码 L156–L163 顺序：<code>try saveSettings {；if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；$0.devices[index] = profile；…；$0.devices.append(profile)；if select { $0.selectedDevice = profile.id }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:).closure@try-savesettings.closure@if-let-index-0-devices-firstindex-where#closure#closure($0)#callsite#if let index = $0.devices.firstIndex(where:</code>；框架动态调用：TrayController.saveSettings 同步调用变更闭包。
状态与副作用：源码可见写入/调用：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；$0.devices[index] = profile；$0.devices.append(profile)
并发及生命周期：同步修改 saveSettings 的本地副本。
边界条件：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；if select { $0.selectedDevice = profile.id }
算法及性能：单个设置/设备命令编排为 O(1)；磁盘或 BLE 延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.storeProfile(_:select:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>。
语法位置：try saveSettings；源码定位 L156–L163。
触发条件：storeProfile 调用 saveSettings 时执行。
捕获值：捕获 profile 与 select；inout 参数为 updated AppSettings。
输入输出与状态变化：命中首个相同 ID 时替换；未命中时 append；按 select 更新 selectedDevice。

<a id="sym-traydevices-traycontroller-storeprofile-select-closure-try-savesettings-closure-if-let-index-0-devices-firstindex-where-closure-sig1"></a>
### <code>TrayController.storeProfile(_:select:).closure@try-savesettings.closure@if-let-index-0-devices-firstindex-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:).closure@try-savesettings.closure@if-let-index-0-devices-firstindex-where#closure#closure($0)#callsite#if let index = $0.devices.firstIndex(where:
完整签名：<code>closure($0)</code>；起止行：157–157；访问级别：private；所属类型/上下文：TrayController.storeProfile(_:select:).closure@try-savesettings。
功能与设计目的：查找与 profile.id 相同的设备资料索引。
输入参数：$0
返回值与错误：Bool；匹配时 firstIndex 返回索引，否则 nil；不抛错。
实现流程：源码 L157–L157 顺序：<code>if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:).closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Array.firstIndex(where:) 同步调用谓词。
状态与副作用：源码可见写入/调用：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {
并发及生命周期：同步逐项比较。
边界条件：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {
算法及性能：单次谓词 O(1)；父级 removeAll/firstIndex/first(where:) 线性扫描，O(n)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.storeProfile(_:select:).closure@try-savesettings；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:).closure@try-savesettings#closure#closure($0)#callsite#try saveSettings</code>。
语法位置：if let index = $0.devices.firstIndex(where:；源码定位 L157–L157。
触发条件：storeProfile 的 firstIndex(where:) 遍历 devices 时执行。
捕获值：捕获 profile.id；$0 为当前 DeviceProfile。
输入输出与状态变化：比较 $0.id == profile.id，不修改元素。

<a id="sym-traydevices-traycontroller-boot-method-sig1"></a>
### <code>TrayController.boot(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)
完整签名：<code>private func boot(_ device: TrayDevice)</code>；起止行：166–205；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：验证凭据，创建 DeviceSession，等待旧任务退出后安装回调并启动。
输入参数：_ device: TrayDevice
返回值与错误：Void；不抛错。
实现流程：验证 enabled/MAC/token；构造 DeviceSession；MainActor Task 等待 retiring 并核对身份；安装 snapshot/peripheral/log handler 和 poll interval；调用 start 并同步设置连接。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.loadDevices()#method#func loadDevices()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.toggleActiveDevice()#method#func toggleActiveDevice()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.apply(_:to:)#method#func apply(_ snap: DeviceSnapshot, to device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.storeProfile(_:select:)#method#private func storeProfile(_ profile: DeviceProfile, select: Bool) throws</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.updateSettingsConnection(_:)#method#private func updateSettingsConnection(_ device: TrayDevice)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let profile = device.profile；guard profile.enabled, let mac = profile.macBytes, let token = profile.tokenBytes else {；device.snapshot.status = profile.enabled ? &quot;配对凭据无效&quot; : &quot;已停用&quot;
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：guard profile.enabled, let mac = profile.macBytes, let token = profile.tokenBytes else {；guard !Task.isCancelled, device?.session === session else { return }；guard let self, let device, let session, device.session === session else { return }
算法及性能：固定步骤创建 session/Task；BLE 扫描、认证和连接耗时未量测。
需求及验证证据：需求编号 R-04；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-sig1"></a>
### <code>TrayController.boot(_:).closure@device-connection-task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task
完整签名：<code>closure()</code>；起止行：178–203；访问级别：private；所属类型/上下文：TrayController.boot(_:)。
功能与设计目的：等待前一会话退役完成，确认 Task 未取消且 session 仍是设备当前会话，再注册快照、外设和日志回调并启动会话。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Task<Void, Never>；内部 start 错误由 DeviceSession 处理；本 Task 不抛出。
实现流程：源码 L178–L203 顺序：<code>device.connection = Task { @MainActor [weak self, weak device, session] in；await retiring?.value；guard !Task.isCancelled, device?.session === session else { return }；…；await session.setLogHandler { line in log.write(&quot;[ble] \(line)&quot;) }；await session.start()</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setloghandler#closure#closure(line)#callsite#await session.setLogHandler</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler#closure#closure(uuid)#callsite#await session.setPeripheralHandler</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler#closure#closure(snap)#callsite#await session.setSnapshotHandler</code>；框架动态调用：Swift Task 调度器执行连接任务。
状态与副作用：源码可见写入/调用：device.connection = Task { @MainActor [weak self, weak device, session] in；await session.setSnapshotHandler { [weak self, weak device, weak session] snap in；await session.setPeripheralHandler { [weak self, weak device, weak session] uuid in
并发及生命周期：继承调用上下文并在 MainActor 启动；await 退役任务、安装回调、设置轮询间隔后启动 session。
边界条件：guard !Task.isCancelled, device?.session === session else { return }；guard let self, let device, let session, device.session === session else { return }；guard let self, let device, let session, device.session === session else { return }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.boot(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>。
语法位置：device.connection = Task；源码定位 L178–L203。
触发条件：boot 创建并保存 device.connection 时开始。
捕获值：[weak self, weak device, session]；使用 poll、log、retiring 与 session；弱引用避免控制器和设备被任务长期持有。
输入输出与状态变化：完成连接前多次核对取消状态和 session 身份；调用 session.start。

<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setsnapshothandler-closure-sig1"></a>
### <code>TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler#closure#closure(snap)#callsite#await session.setSnapshotHandler
完整签名：<code>closure(snap)</code>；起止行：181–186；访问级别：private；所属类型/上下文：TrayController.boot(_:).closure@device-connection-task。
功能与设计目的：接收 DeviceSession 发布的新快照，并交给主队列回调处理。
输入参数：snap
返回值与错误：Void；不抛错。
实现流程：源码 L181–L186 顺序：<code>await session.setSnapshotHandler { [weak self, weak device, weak session] snap in；DispatchQueue.main.async {；guard let self, let device, let session, device.session === session else { return }；self.apply(snap, to: device)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>；框架动态调用：DeviceSession 收到快照时调用已注册回调。
状态与副作用：源码可见写入/调用：await session.setSnapshotHandler { [weak self, weak device, weak session] snap in
并发及生命周期：由 DeviceSession 回调调用；仅将快照转交至 DispatchQueue.main。
边界条件：guard let self, let device, let session, device.session === session else { return }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.boot(_:).closure@device-connection-task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>。
语法位置：await session.setSnapshotHandler；源码定位 L181–L186。
触发条件：session 调用 snapshot handler 产生新 DeviceSnapshot 时。
捕获值：弱捕获 self、device、session；参数 snap。
输入输出与状态变化：不直接修改状态；把 snap 传入主队列闭包。

<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setsnapshothandler-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：<code>closure()</code>；起止行：182–185；访问级别：private；所属类型/上下文：TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler。
功能与设计目的：在主队列确认回调仍属于当前设备会话后应用快照。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；不抛错。
实现流程：源码 L182–L185 顺序：<code>DispatchQueue.main.async {；guard let self, let device, let session, device.session === session else { return }；self.apply(snap, to: device)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler#closure#closure(snap)#callsite#await session.setSnapshotHandler</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：DispatchQueue.main 执行排队闭包。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：DispatchQueue.main 异步执行；先解弱引用并核对 device.session === session。
边界条件：guard let self, let device, let session, device.session === session else { return }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setsnapshothandler#closure#closure(snap)#callsite#await session.setSnapshotHandler</code>。
语法位置：DispatchQueue.main.async；源码定位 L182–L185。
触发条件：上游快照 handler 将工作排入主队列后。
捕获值：弱捕获 self、device、session；捕获 snap。
输入输出与状态变化：有效时调用 self.apply(snap,to:device)；旧会话、已释放对象不更新。

<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setperipheralhandler-closure-sig1"></a>
### <code>TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler#closure#closure(uuid)#callsite#await session.setPeripheralHandler
完整签名：<code>closure(uuid)</code>；起止行：187–199；访问级别：private；所属类型/上下文：TrayController.boot(_:).closure@device-connection-task。
功能与设计目的：接收 BLE 层报告的外设 UUID 并排入主队列持久化。
输入参数：uuid
返回值与错误：Void；内部保存失败捕获后写日志，不向 BLE 回调抛错。
实现流程：源码 L187–L199 顺序：<code>await session.setPeripheralHandler { [weak self, weak device, weak session] uuid in；DispatchQueue.main.async {；guard let self, let device, let session, device.session === session else { return }；…；} catch {；log.write(&quot;[tray] 保存蓝牙标识失败：\(error)&quot;)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async</code>；框架动态调用：DeviceSession 发现外设时调用已注册回调。
状态与副作用：源码可见写入/调用：await session.setPeripheralHandler { [weak self, weak device, weak session] uuid in；var profile = device.profile；profile.peripheralId = uuid.uuidString
并发及生命周期：由 DeviceSession 回调调用；创建主队列异步工作。
边界条件：guard let self, let device, let session, device.session === session else { return }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.boot(_:).closure@device-connection-task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>。
语法位置：await session.setPeripheralHandler；源码定位 L187–L199。
触发条件：DeviceSession 发现或确认 peripheral UUID 时。
捕获值：弱捕获 self、device、session；捕获 log；参数 uuid。
输入输出与状态变化：未直接改设备状态；将 uuid 转成文本传入主队列任务。

<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setperipheralhandler-closure-dispatchqueue-main-async-closure-sig1"></a>
### <code>TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler.closure@dispatchqueue-main-async</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler.closure@dispatchqueue-main-async#closure#closure()#callsite#DispatchQueue.main.async
完整签名：<code>closure()</code>；起止行：188–198；访问级别：private；所属类型/上下文：TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler。
功能与设计目的：核对会话身份后保存 peripheralId 并更新设备资料；保存失败时写日志。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；saveSettings 错误在闭包内 catch 并记录。
实现流程：源码 L188–L198 顺序：<code>DispatchQueue.main.async {；guard let self, let device, let session, device.session === session else { return }；var profile = device.profile；…；} catch {；log.write(&quot;[tray] 保存蓝牙标识失败：\(error)&quot;)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler#closure#closure(uuid)#callsite#await session.setPeripheralHandler</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：DispatchQueue.main 执行排队闭包。
状态与副作用：源码可见写入/调用：var profile = device.profile；profile.peripheralId = uuid.uuidString；device.profile = profile
并发及生命周期：DispatchQueue.main 异步执行；不会向 DeviceSession 回调传播磁盘异常。
边界条件：guard let self, let device, let session, device.session === session else { return }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setperipheralhandler#closure#closure(uuid)#callsite#await session.setPeripheralHandler</code>。
语法位置：DispatchQueue.main.async；源码定位 L188–L198。
触发条件：外设 UUID handler 将工作排入主队列后。
捕获值：弱捕获 self、device、session；捕获 uuid、log。
输入输出与状态变化：复制 profile、更新 peripheralId；成功后更新 device.profile，失败时 log.write。

<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setloghandler-closure-sig1"></a>
### <code>TrayController.boot(_:).closure@device-connection-task.closure@await-session-setloghandler</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task.closure@await-session-setloghandler#closure#closure(line)#callsite#await session.setLogHandler
完整签名：<code>closure(line)</code>；起止行：201–201；访问级别：private；所属类型/上下文：TrayController.boot(_:).closure@device-connection-task。
功能与设计目的：将 BLE 会话日志加上 [ble] 前缀后写入应用日志。
输入参数：line
返回值与错误：Void；日志写入接口不抛错。
实现流程：源码 L201–L201 顺序：<code>await session.setLogHandler { line in log.write(&quot;[ble] \(line)&quot;) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：DeviceSession 写日志时调用已注册回调。
状态与副作用：源码可见写入/调用：await session.setLogHandler { line in log.write(&quot;[ble] \(line)&quot;) }
并发及生命周期：由 DeviceSession 在其日志事件发生时调用；只执行同步日志转发。
边界条件：源码范围无独立条件分支。
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.boot(_:).closure@device-connection-task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:).closure@device-connection-task#closure#closure()#callsite#device.connection = Task</code>。
语法位置：await session.setLogHandler；源码定位 L201–L201。
触发条件：session 产生一条日志时。
捕获值：捕获 log；参数 line。
输入输出与状态变化：不改变设备或会话状态，只调用 log.write。

<a id="sym-traydevices-traycontroller-stop-method-sig1"></a>
### <code>TrayController.stop(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)
完整签名：<code>func stop(_ device: TrayDevice)</code>；起止行：207–227；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：取消连接、串行停止会话并重置快照/历史/采集状态。
输入参数：_ device: TrayDevice
返回值与错误：Void；不抛错。
实现流程：清除 session 并取消 connection；retiring Task 按序等待前一退役、session.stop 和 connection；重置 snapshot/history/busy/error/feedback，更新设置连接。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice()#method#@objc func forgetActiveDevice()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.toggleActiveDevice()#method#func toggleActiveDevice()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:).closure@device-retiring-task#closure#closure()#callsite#device.retiring = Task</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.updateSettingsConnection(_:)#method#private func updateSettingsConnection(_ device: TrayDevice)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if let session = device.session {；device.session = nil；let connection = device.connection
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：if let session = device.session {
算法及性能：固定次数状态更新并创建收尾 Task；session.stop 与连接结束耗时未量测。
需求及验证证据：需求编号 R-04；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-stop-closure-device-retiring-task-closure-sig1"></a>
### <code>TrayController.stop(_:).closure@device-retiring-task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:).closure@device-retiring-task#closure#closure()#callsite#device.retiring = Task
完整签名：<code>closure()</code>；起止行：214–218；访问级别：internal；所属类型/上下文：TrayController.stop(_:)。
功能与设计目的：按序等待旧退役任务、停止当前 DeviceSession，再等待其连接 Task 结束。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Task<Void, Never>；闭包不抛错。
实现流程：源码 L214–L218 顺序：<code>device.retiring = Task {；await retiring?.value；await session.stop()；await connection?.value</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Swift Task 调度器执行退役任务。
状态与副作用：源码可见写入/调用：device.retiring = Task {
并发及生命周期：异步串行收尾；await retiring、session.stop() 和 connection.value。
边界条件：源码范围无独立条件分支。
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.stop(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)</code>。
语法位置：device.retiring = Task；源码定位 L214–L218。
触发条件：stop 在存在 session 时创建并保存 device.retiring 后开始。
捕获值：捕获 retiring、session、connection。
输入输出与状态变化：完成设备运行资源收尾；随后 stop 同步清空快照、历史边界及面板状态。

<a id="sym-traydevices-traycontroller-apply-to-method-sig1"></a>
### <code>TrayController.apply(_:to:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.apply(_:to:)#method#func apply(_ snap: DeviceSnapshot, to device: TrayDevice)
完整签名：<code>func apply(_ snap: DeviceSnapshot, to device: TrayDevice)</code>；起止行：229–249；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：忽略相同快照；更新历史和状态；连接变化同步选项、设置绑定和时钟。
输入参数：_ snap: DeviceSnapshot, to device: TrayDevice
返回值与错误：Void；不抛错。
实现流程：比较新旧快照；变化时写 snapshot，时间/连接变化时追加 history；连接变化刷新选择/设置并 step schedule；总功率变化更新标题；活动设备变化同步菜单和面板。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:)#method#private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -&gt; Void)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices()#method#private func publishChoices()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.updateSettingsConnection(_:)#method#private func updateSettingsConnection(_ device: TrayDevice)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let old = device.snapshot；device.snapshot = snap；if PanelModel.isPresenting { panel.model.snapshot = snap }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard old != snap else { return }；if old.at != snap.at || old.connected != snap.connected {；if old.connected != snap.connected {
算法及性能：常数次快照比较及状态更新；满足条件时追加历史点为摊销 O(1)。
需求及验证证据：需求编号 R-05；底层相关测试：ModelsTests.testSnapshotSumsTotal、testMissingPortReadingDoesNotShowOrSumStalePower、testIdlePortDoesNotContributeItsLastReading、testDisabledMergedPortCannotOwnOrContributeItsLastReading、testIdlePortDetail、testMergedPairC3OwnsTheReading、testMergedPairAOwnsWhenC3Idle、testMergedPairBothWorkingPrefersC3、testNotMergedKeepsOriginalBehavior、PowerHistoryTests.testBreaksAreNegative；仅覆盖 Core 快照/历史，不直接调用 TrayController.apply；本轮未执行。

<a id="sym-traydevices-traycontroller-publishchoices-method-sig1"></a>
### <code>TrayController.publishChoices()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices()#method#private func publishChoices()
完整签名：<code>private func publishChoices()</code>；起止行：251–255；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：按设置顺序生成连接状态选项并发布给 PanelModel。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L251–L255 顺序：<code>private func publishChoices() {；panel.model.devices = settings.devices.compactMap { profile in；devices[profile.id].map { DeviceChoice(profile: $0.profile, connected: $0.snapshot.connected) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.apply(_:to:)#method#func apply(_ snap: DeviceSnapshot, to device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap#closure#closure(profile)#callsite#panel.model.devices = settings.devices.compactMap</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：panel.model.devices = settings.devices.compactMap { profile in
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：compactMap 遍历 settings.devices，O(n)，创建至多 n 个 DeviceChoice。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-sig1"></a>
### <code>TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap#closure#closure(profile)#callsite#panel.model.devices = settings.devices.compactMap
完整签名：<code>closure(profile)</code>；起止行：252–254；访问级别：private；所属类型/上下文：TrayController.publishChoices()。
功能与设计目的：把设置中的 DeviceProfile 转成当前可运行设备选择项；未找到运行时设备时跳过。
输入参数：profile
返回值与错误：DeviceChoice?；compactMap 丢弃 nil；不抛错。
实现流程：源码 L252–L254 顺序：<code>panel.model.devices = settings.devices.compactMap { profile in；devices[profile.id].map { DeviceChoice(profile: $0.profile, connected: $0.snapshot.connected) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices()#method#private func publishChoices()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap.closure@devices-profile-id-map#closure#closure($0)#callsite#devices[profile.id].map</code>；框架动态调用：Array.compactMap 同步调用转换闭包。
状态与副作用：源码可见写入/调用：panel.model.devices = settings.devices.compactMap { profile in
并发及生命周期：同步遍历 settings.devices 并读取设备字典。
边界条件：源码范围无独立条件分支。
算法及性能：每项处理 O(1)；父级集合映射 O(n)，输出空间与保留记录数成正比。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.publishChoices()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices()#method#private func publishChoices()</code>。
语法位置：panel.model.devices = settings.devices.compactMap；源码定位 L252–L254。
触发条件：publishChoices 更新面板设备列表时逐项执行。
捕获值：隐式读取 self.devices；参数 profile。
输入输出与状态变化：仅构造值，不改设置或设备状态。

<a id="sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-devices-profile-id-map-closure-sig1"></a>
### <code>TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap.closure@devices-profile-id-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap.closure@devices-profile-id-map#closure#closure($0)#callsite#devices[profile.id].map
完整签名：<code>closure($0)</code>；起止行：253–253；访问级别：private；所属类型/上下文：TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap。
功能与设计目的：为已存在的 TrayDevice 创建 DeviceChoice，显示其 profile 与连接状态。
输入参数：$0
返回值与错误：DeviceChoice；map 返回单个选择项；不抛错。
实现流程：源码 L253–L253 顺序：<code>devices[profile.id].map { DeviceChoice(profile: $0.profile, connected: $0.snapshot.connected) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap#closure#closure(profile)#callsite#panel.model.devices = settings.devices.compactMap</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Optional.map 同步调用转换闭包。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步读取设备快照。
边界条件：源码范围无独立条件分支。
算法及性能：每项处理 O(1)；父级集合映射 O(n)，输出空间与保留记录数成正比。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap#closure#closure(profile)#callsite#panel.model.devices = settings.devices.compactMap</code>。
语法位置：devices[profile.id].map；源码定位 L253–L253。
触发条件：compactMap 闭包查到 devices[profile.id] 后调用 map。
捕获值：参数 $0 为 TrayDevice；捕获 profile。
输入输出与状态变化：返回 DeviceChoice(profile:connected:)；不修改设备。

<a id="sym-traydevices-traycontroller-showselection-method-sig1"></a>
### <code>TrayController.showSelection()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showSelection()#method#private func showSelection()
完整签名：<code>private func showSelection()</code>；起止行：257–271；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：把活动设备快照、错误、忙碌和采集状态同步到 PanelModel。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L257–L271 顺序：<code>private func showSelection() {；let model = panel.model, device = activeDevice；model.device = device；…；updateTitle()；refreshMenuStatus()</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.forgetActiveDevice()#method#@objc func forgetActiveDevice()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.loadDevices()#method#func loadDevices()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.renameActiveDevice()#method#@objc func renameActiveDevice()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.selectDevice(_:)#method#func selectDevice(_ id: String)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.showWizard(for:)#method#func showWizard(for target: TrayDevice?)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.toggleActiveDevice()#method#func toggleActiveDevice()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishChoices()#method#private func publishChoices()</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let model = panel.model, device = activeDevice；model.device = device；model.deviceAddress = device?.profile.id ?? &quot;&quot;
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：字段复制为 O(1)；publishChoices 另有 O(n) 设备遍历。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-updatesettingsconnection-method-sig1"></a>
### <code>TrayController.updateSettingsConnection(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.updateSettingsConnection(_:)#method#private func updateSettingsConnection(_ device: TrayDevice)
完整签名：<code>private func updateSettingsConnection(_ device: TrayDevice)</code>；起止行：273–275；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：将设备连接变化交给 SettingsController 更新绑定。
输入参数：_ device: TrayDevice
返回值与错误：Void；不抛错。
实现流程：源码 L273–L275 顺序：<code>private func updateSettingsConnection(_ device: TrayDevice) {；SettingsController.shared.updateConnection(device)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.apply(_:to:)#method#func apply(_ snap: DeviceSnapshot, to device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.boot(_:)#method#private func boot(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.renameActiveDevice()#method#@objc func renameActiveDevice()</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.stop(_:)#method#func stop(_ device: TrayDevice)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：单次 SettingsController 方法调用，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-setport-method-sig1"></a>
### <code>TrayController.setPort(_:_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)
完整签名：<code>func setPort(_ index: Int, _ enabled: Bool)</code>；起止行：277–282；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：将 0 基端口启停交给 control 并附加反馈文案。
输入参数：_ index: Int, _ enabled: Bool
返回值与错误：Void；不抛错。
实现流程：源码 L277–L282 顺序：<code>func setPort(_ index: Int, _ enabled: Bool) {；let port = PortData.portName(index + 1)；control(pending: &quot;\(port) · 等待设备确认…&quot;, confirmed: &quot;\(port) · 设备已确认\(enabled ? &quot;开启&quot; : &quot;关闭&quot;)&quot;) {；try await $0.setPortEnabled(index, enabled)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:)#method#private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -&gt; Void)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:).closure@control-pending-port-confirmed-port-enabled#closure#closure($0)#callsite#control(pending: &quot;\(port) · 等待设备确认…&quot;, confirmed: &quot;\(port) · 设备已确认\(enabled ? &quot;开启&quot; : &quot;关闭&quot;)&quot;) {</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let port = PortData.portName(index + 1)；try await $0.setPortEnabled(index, enabled)
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：源码范围无独立条件分支。
算法及性能：创建控制闭包为 O(1)；BLE 命令等待和设备回读耗时未量测。
需求及验证证据：需求编号 R-06；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-setport-closure-control-pending-port-confirmed-port-enabled-closure-sig1"></a>
### <code>TrayController.setPort(_:_:).closure@control-pending-port-confirmed-port-enabled</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:).closure@control-pending-port-confirmed-port-enabled#closure#closure($0)#callsite#control(pending: "\(port) · 等待设备确认…", confirmed: "\(port) · 设备已确认\(enabled ? "开启" : "关闭")") {
完整签名：<code>closure($0)</code>；起止行：279–281；访问级别：internal；所属类型/上下文：TrayController.setPort(_:_:)。
功能与设计目的：向当前 DeviceSession 发送指定端口的开关命令。
输入参数：$0
返回值与错误：Void；setPortEnabled 错误沿 async throws 命令闭包传至 control 的 Task catch。
实现流程：源码 L279–L281 顺序：<code>control(pending: &quot;\(port) · 等待设备确认…&quot;, confirmed: &quot;\(port) · 设备已确认\(enabled ? &quot;开启&quot; : &quot;关闭&quot;)&quot;) {；try await $0.setPortEnabled(index, enabled)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：TrayController.control 的 Task 调用命令闭包。
状态与副作用：源码可见写入/调用：try await $0.setPortEnabled(index, enabled)
并发及生命周期：异步等待设备命令响应。
边界条件：源码范围无独立条件分支。
算法及性能：单个设置/设备命令编排为 O(1)；磁盘或 BLE 延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.setPort(_:_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)</code>。
语法位置：control(pending: "\(port) · 等待设备确认…", confirmed: "\(port) · 设备已确认\(enabled ? "开启" : "关闭")") {；源码定位 L279–L281。
触发条件：setPort 调用 control 后，由 control Task 执行命令。
捕获值：捕获 index、enabled；参数 $0 为当前 DeviceSession；外层 port 文本用于状态提示。
输入输出与状态变化：仅发送 BLE 写入并等待回读；结果由 control 更新提示状态。

<a id="sym-traydevices-traycontroller-setscene-method-sig1"></a>
### <code>TrayController.setScene(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setScene(_:)#method#func setScene(_ mode: Int)
完整签名：<code>func setScene(_ mode: Int)</code>；起止行：284–286；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：将场景模式命令交给统一 control。
输入参数：_ mode: Int
返回值与错误：Void；不抛错。
实现流程：源码 L284–L286 顺序：<code>func setScene(_ mode: Int) {；control { try await $0.setSceneMode(mode) }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setScene(_:).closure@control#closure#closure($0)#callsite#control</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：control { try await $0.setSceneMode(mode) }
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：源码范围无独立条件分支。
算法及性能：创建控制闭包为 O(1)；BLE 命令等待和设备回读耗时未量测。
需求及验证证据：需求编号 R-07；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-setscene-closure-control-closure-sig1"></a>
### <code>TrayController.setScene(_:).closure@control</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setScene(_:).closure@control#closure#closure($0)#callsite#control
完整签名：<code>closure($0)</code>；起止行：285–285；访问级别：internal；所属类型/上下文：TrayController.setScene(_:)。
功能与设计目的：向当前 DeviceSession 发送充电模式命令。
输入参数：$0
返回值与错误：Void；setSceneMode 错误沿 async throws 命令闭包传至 control 的 Task catch。
实现流程：源码 L285–L285 顺序：<code>control { try await $0.setSceneMode(mode) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setScene(_:)#method#func setScene(_ mode: Int)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：TrayController.control 的 Task 调用命令闭包。
状态与副作用：源码可见写入/调用：control { try await $0.setSceneMode(mode) }
并发及生命周期：异步等待设备命令响应。
边界条件：源码范围无独立条件分支。
算法及性能：单个设置/设备命令编排为 O(1)；磁盘或 BLE 延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.setScene(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setScene(_:)#method#func setScene(_ mode: Int)</code>。
语法位置：control；源码定位 L285–L285。
触发条件：setScene 调用 control 后，由 control Task 执行命令。
捕获值：捕获 mode；参数 $0 为当前 DeviceSession。
输入输出与状态变化：仅发送 BLE 设置；结果由 control 读取快照并刷新提示。

<a id="sym-traydevices-traycontroller-control-pending-confirmed-method-sig1"></a>
### <code>TrayController.control(pending:confirmed:_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:)#method#private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -> Void)
完整签名：<code>private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -&gt; Void)</code>；起止行：288–319；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：校验活动会话后乐观设 busy；异步执行命令、回读并按会话身份提交结果。
输入参数：pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -> Void
返回值与错误：Void)；throws 错误由调用者处理。
实现流程：验证设备/session/connected/busy；先发布 busy 和 pending；MainActor Task 执行 command 并回读 snapshot；同会话时 apply/confirmed；catch 写错误/日志；末尾清 busy 并同步活动面板。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.setPort(_:_:)#method#func setPort(_ index: Int, _ enabled: Bool)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.apply(_:to:)#method#func apply(_ snap: DeviceSnapshot, to device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:).closure@task#closure#closure()#callsite#Task</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：private func control(pending: String? = nil, confirmed: String? = nil,；guard let device = activeDevice, let session = device.session,；device.busy = true
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：guard let device = activeDevice, let session = device.session,；guard device.session === session else { return }；guard device.session === session else { return }
算法及性能：固定状态更新并启动一个 Task；设备命令与快照读取延迟未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-control-pending-confirmed-closure-task-closure-sig1"></a>
### <code>TrayController.control(pending:confirmed:_:).closure@task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:).closure@task#closure#closure()#callsite#Task
完整签名：<code>closure()</code>；起止行：298–318；访问级别：private；所属类型/上下文：TrayController.control(pending:confirmed:_:)。
功能与设计目的：运行设备控制命令，读取新快照并更新设备/面板；失败时显示错误并记录日志，最后清除 busy。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包内 catch command 错误，不向调用者抛出。
实现流程：源码 L298–L318 顺序：<code>Task { @MainActor in；do {；try await command(session)；…；panel.model.portFeedback = device.portFeedback；panel.model.busy = false</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:)#method#private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -&gt; Void)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Swift Task 调度器执行控制任务。
状态与副作用：源码可见写入/调用：let snap = await session.snapshot；device.portFeedback = confirmed；device.portFeedback = nil
并发及生命周期：MainActor Task；await 命令与 session.snapshot，每次 await 后验证当前 session 身份。
边界条件：guard device.session === session else { return }；guard device.session === session else { return }；guard device.session === session else { return }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.control(pending:confirmed:_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.control(pending:confirmed:_:)#method#private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -&gt; Void)</code>。
语法位置：Task；源码定位 L298–L318。
触发条件：control 通过 guard 后创建 Task 时开始。
捕获值：捕获 self、device、session、command、confirmed；使用 pending 设置初始反馈。
输入输出与状态变化：成功应用快照并设置确认文案；失败清反馈并写错误；旧会话返回不污染新设备。

<a id="sym-traydevices-traycontroller-startcapture-method-sig1"></a>
### <code>TrayController.startCapture(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:)#method#func startCapture(_ port: Int)
完整签名：<code>func startCapture(_ port: Int)</code>；起止行：321–378；访问级别：internal；所属类型/上下文：TrayController。
功能与设计目的：建立采集 ID 和初态，协调 DeviceSession 回调、记录归档和结果窗口。
输入参数：_ port: Int
返回值与错误：Void；不抛错。
实现流程：校验已连接且无 capture；建立 UUID/初态并发布；启动 session.startCapture；更新/结束回调回 MainActor 校验 ID；结束时补设备信息、保存记录、清状态并可显示结果；核对启动结果和 session 身份。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.clearCapture(_:id:)#method#private func clearCapture(_ device: TrayDevice, id: UUID)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishCapture(_:)#method#private func publishCapture(_ device: TrayDevice)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task#closure#closure()#callsite#Task</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let device = activeDevice, let session = device.session,；let id = UUID()；let profile = device.profile
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：guard let device = activeDevice, let session = device.session,；guard let owner = self, let captureDevice = device else { return }；guard let self, let device, device.captureID == id else { return }
算法及性能：启动阶段 O(1)；结束时复制并映射 r 条报告记录，O(r)。
需求及验证证据：需求编号 R-11；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task#closure#closure()#callsite#Task
完整签名：<code>closure()</code>；起止行：332–377；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:)。
功能与设计目的：启动指定端口采集、接收增量统计和结束记录；校验采集 ID 与会话身份后发布或清理状态。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；await startCapture 返回 Bool；异常按 DeviceSession 接口处理；闭包不抛出。
实现流程：源码 L332–L377 顺序：<code>Task { @MainActor [weak self, weak device, session] in；guard let owner = self, let captureDevice = device else { return }；let started = await session.startCapture(port: port, onUpdate: { [weak self, weak device] stats in；…；captureDevice.captureStartedAt = Date()；owner.publishCapture(captureDevice)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:)#method#func startCapture(_ port: Int)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate#closure#closure(stats)#callsite#let started = await session.startCapture(port: port, onUpdate:</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish#closure#closure(results)#callsite#}, onFinish:</code>；框架动态调用：Swift Task 调度器执行采集启动与收尾任务。
状态与副作用：源码可见写入/调用：guard let owner = self, let captureDevice = device else { return }；let started = await session.startCapture(port: port, onUpdate: { [weak self, weak device] stats in；device.captureStats = stats
并发及生命周期：MainActor Task，跨 BLE await；注册 onUpdate/onFinish 回调后再校验采集及 session 身份。
边界条件：guard let owner = self, let captureDevice = device else { return }；guard let self, let device, device.captureID == id else { return }；if device === self.activeDevice { self.panel.model.captureStats = stats }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:)#method#func startCapture(_ port: Int)</code>。
语法位置：Task；源码定位 L332–L377。
触发条件：startCapture 在设置 captureID 后创建 Task。
捕获值：[weak self, weak device, session]；捕获 id、profile、port；创建的回调再捕获必要标识。
输入输出与状态变化：started=false 时设置设备错误并清理；成功时保存端口与开始时间；会话已切换时停止旧采集。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-let-started-await-session-startcapture-port-port-onupdate-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate#closure#closure(stats)#callsite#let started = await session.startCapture(port: port, onUpdate:
完整签名：<code>closure(stats)</code>；起止行：334–340；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:).closure@task。
功能与设计目的：接收 CaptureAccumulator 更新并排入 MainActor 更新对应设备及当前面板。
输入参数：stats
返回值与错误：Void；不抛错。
实现流程：源码 L334–L340 顺序：<code>let started = await session.startCapture(port: port, onUpdate: { [weak self, weak device] stats in；Task { @MainActor in；guard let self, let device, device.captureID == id else { return }；…；if device === self.activeDevice { self.panel.model.captureStats = stats }；}, onFinish: { [weak self, weak device] results in</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task#closure#closure()#callsite#Task</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate.closure@task#closure#closure()#callsite#Task</code>；框架动态调用：DeviceSession 采样更新时调用 onUpdate。
状态与副作用：源码可见写入/调用：let started = await session.startCapture(port: port, onUpdate: { [weak self, weak device] stats in；device.captureStats = stats；if device === self.activeDevice { self.panel.model.captureStats = stats }
并发及生命周期：DeviceSession 的 onUpdate 回调创建一个 MainActor Task。
边界条件：guard let self, let device, device.captureID == id else { return }；if device === self.activeDevice { self.panel.model.captureStats = stats }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:).closure@task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task#closure#closure()#callsite#Task</code>。
语法位置：let started = await session.startCapture(port: port, onUpdate:；源码定位 L334–L340。
触发条件：采集过程中统计变化时。
捕获值：弱捕获 self、device；捕获采集 id；参数 stats。
输入输出与状态变化：仅当 device.captureID 仍等于 id 时更新 captureStats；活动设备同步更新面板。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-let-started-await-session-startcapture-port-port-onupdate-closure-task-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate.closure@task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate.closure@task#closure#closure()#callsite#Task
完整签名：<code>closure()</code>；起止行：335–339；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate。
功能与设计目的：在主 actor 确认采集 ID 仍有效后更新设备及面板统计。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；不抛错。
实现流程：源码 L335–L339 顺序：<code>Task { @MainActor in；guard let self, let device, device.captureID == id else { return }；device.captureStats = stats；if device === self.activeDevice { self.panel.model.captureStats = stats }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate#closure#closure(stats)#callsite#let started = await session.startCapture(port: port, onUpdate:</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Swift Task 调度器执行主 actor 更新。
状态与副作用：源码可见写入/调用：device.captureStats = stats；if device === self.activeDevice { self.panel.model.captureStats = stats }
并发及生命周期：MainActor Task 异步执行。
边界条件：guard let self, let device, device.captureID == id else { return }；if device === self.activeDevice { self.panel.model.captureStats = stats }
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@let-started-await-session-startcapture-port-port-onupdate#closure#closure(stats)#callsite#let started = await session.startCapture(port: port, onUpdate:</code>。
语法位置：Task；源码定位 L335–L339。
触发条件：onUpdate 回调将更新排入主 actor 后。
捕获值：弱捕获 self、device；捕获 id、stats。
输入输出与状态变化：captureID 不匹配即返回；否则更新 device.captureStats，当前设备再更新 panel.model.captureStats。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task.closure@onfinish</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish#closure#closure(results)#callsite#}, onFinish:
完整签名：<code>closure(results)</code>；起止行：340–358；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:).closure@task。
功能与设计目的：接收采集完成记录，等待主 actor 保存与展示流程结束。
输入参数：results
返回值与错误：Void；回调本身不抛错，内部 Task 捕获处理状态。
实现流程：源码 L340–L358 顺序：<code>}, onFinish: { [weak self, weak device] results in；let finish = Task { @MainActor [weak self, weak device] in；guard let self else { return }；…；await finish.value；})</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task#closure#closure()#callsite#Task</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task#closure#closure()#callsite#let finish = Task</code>；框架动态调用：DeviceSession 完成采集时调用 onFinish。
状态与副作用：源码可见写入/调用：let finish = Task { @MainActor [weak self, weak device] in；let records = results.map { record in；var record = record
并发及生命周期：创建 MainActor Task 并 await finish.value，保证完成回调返回前收尾完成。
边界条件：guard let self else { return }；guard let device, device.captureID == id else { return }；if device === self.activeDevice, let focused = records.first(where: { $0.portIndex == port }) {
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:).closure@task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task#closure#closure()#callsite#Task</code>。
语法位置：}, onFinish:；源码定位 L340–L358。
触发条件：DeviceSession 完成采集并调用 onFinish 时。
捕获值：弱捕获 self、device；捕获 results、profile、id、port。
输入输出与状态变化：把记录元数据补齐，保存归档，按当前设备及目标端口清理采集状态并打开报告。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task#closure#closure()#callsite#let finish = Task
完整签名：<code>closure()</code>；起止行：341–356；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:).closure@task.closure@onfinish。
功能与设计目的：在主 actor 补齐采集记录的设备名称/MAC、保存归档并结束当前采集；若当前设备有目标端口记录则打开报告。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包内无 throws，持久化失败由 PanelModel.saveCaptures 处理。
实现流程：源码 L341–L356 顺序：<code>let finish = Task { @MainActor [weak self, weak device] in；guard let self else { return }；let records = results.map { record in；…；self.panel.close()；CaptureResultController.shared.show(focused, records: records)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish#closure#closure(results)#callsite#}, onFinish:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task.closure@if-device-self-activedevice-let-focused-records-first-where#closure#closure($0)#callsite#if device === self.activeDevice, let focused = records.first(where:</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task.closure@let-records-results-map#closure#closure(record)#callsite#let records = results.map</code>；框架动态调用：Swift Task 调度器执行主 actor 完成处理。
状态与副作用：源码可见写入/调用：let finish = Task { @MainActor [weak self, weak device] in；let records = results.map { record in；var record = record
并发及生命周期：MainActor Task；调用完成时读取 activeDevice 并更新 UI。
边界条件：guard let self else { return }；guard let device, device.captureID == id else { return }；if device === self.activeDevice, let focused = records.first(where: { $0.portIndex == port }) {
算法及性能：固定数量状态检查与字段更新；等待时间由 BLE、队列和文件写入决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:).closure@task.closure@onfinish；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish#closure#closure(results)#callsite#}, onFinish:</code>。
语法位置：let finish = Task；源码定位 L341–L356。
触发条件：onFinish 收到结果后创建 finish Task。
捕获值：弱捕获 self、device；捕获 results、profile、id、port。
输入输出与状态变化：保存 records；设备仍为同一 captureID 时 clearCapture；目标记录存在且仍为活动设备时关闭面板并显示报告。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-let-records-results-map-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task.closure@let-records-results-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task.closure@let-records-results-map#closure#closure(record)#callsite#let records = results.map
完整签名：<code>closure(record)</code>；起止行：343–348；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task。
功能与设计目的：复制每条 CaptureResult，并填入本次采集设备的 MAC 与名称。
输入参数：record
返回值与错误：CaptureResult；map 返回新记录；不抛错。
实现流程：源码 L343–L348 顺序：<code>let records = results.map { record in；var record = record；record.deviceAddress = profile.mac；record.deviceName = profile.name；return record</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task#closure#closure()#callsite#let finish = Task</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Array.map 同步调用记录转换闭包。
状态与副作用：源码可见写入/调用：let records = results.map { record in；var record = record；record.deviceAddress = profile.mac
并发及生命周期：同步映射记录数组。
边界条件：源码范围无独立条件分支。
算法及性能：每项处理 O(1)；父级集合映射 O(n)，输出空间与保留记录数成正比。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task#closure#closure()#callsite#let finish = Task</code>。
语法位置：let records = results.map；源码定位 L343–L348。
触发条件：完成任务执行 results.map 时对每条记录调用。
捕获值：参数 record；捕获 profile.mac 与 profile.name。
输入输出与状态变化：不改原记录，返回补齐设备地址及名称的副本。

<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-if-device-self-activedevice-let-focused-records-first-where-closure-sig1"></a>
### <code>TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task.closure@if-device-self-activedevice-let-focused-records-first-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task.closure@if-device-self-activedevice-let-focused-records-first-where#closure#closure($0)#callsite#if device === self.activeDevice, let focused = records.first(where:
完整签名：<code>closure($0)</code>；起止行：352–352；访问级别：internal；所属类型/上下文：TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task。
功能与设计目的：查找当前端口对应的采集报告记录。
输入参数：$0
返回值与错误：Bool；first(where:) 使用结果定位首条匹配记录；不抛错。
实现流程：源码 L352–L352 顺序：<code>if device === self.activeDevice, let focused = records.first(where: { $0.portIndex == port }) {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task#closure#closure()#callsite#let finish = Task</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：Array.first(where:) 同步调用谓词。
状态与副作用：源码可见写入/调用：if device === self.activeDevice, let focused = records.first(where: { $0.portIndex == port }) {
并发及生命周期：同步比较记录字段。
边界条件：if device === self.activeDevice, let focused = records.first(where: { $0.portIndex == port }) {
算法及性能：单次谓词 O(1)；父级 removeAll/firstIndex/first(where:) 线性扫描，O(n)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:).closure@task.closure@onfinish.closure@let-finish-task#closure#closure()#callsite#let finish = Task</code>。
语法位置：if device === self.activeDevice, let focused = records.first(where:；源码定位 L352–L352。
触发条件：完成任务为活动设备筛选目标端口报告时逐项调用。
捕获值：捕获 port；参数 $0 为 CaptureResult。
输入输出与状态变化：比较 $0.portIndex == port，不修改记录。

<a id="sym-traydevices-traycontroller-clearcapture-id-method-sig1"></a>
### <code>TrayController.clearCapture(_:id:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.clearCapture(_:id:)#method#private func clearCapture(_ device: TrayDevice, id: UUID)
完整签名：<code>private func clearCapture(_ device: TrayDevice, id: UUID)</code>；起止行：380–387；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：仅清理 ID 匹配的采集状态并同步活动设备。
输入参数：_ device: TrayDevice, id: UUID
返回值与错误：Void；不抛错。
实现流程：源码 L380–L387 顺序：<code>private func clearCapture(_ device: TrayDevice, id: UUID) {；guard device.captureID == id else { return }；device.captureID = nil；…；device.captureStartedAt = nil；publishCapture(device)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:)#method#func startCapture(_ port: Int)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishCapture(_:)#method#private func publishCapture(_ device: TrayDevice)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：device.captureID = nil；device.capturePort = nil；device.captureStats = nil
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard device.captureID == id else { return }
算法及性能：O(1) 检查 UUID 并清空单台设备的采集状态。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-traydevices-traycontroller-publishcapture-method-sig1"></a>
### <code>TrayController.publishCapture(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.publishCapture(_:)#method#private func publishCapture(_ device: TrayDevice)
完整签名：<code>private func publishCapture(_ device: TrayDevice)</code>；起止行：389–394；访问级别：private；所属类型/上下文：TrayController。
功能与设计目的：仅向活动设备面板发布采集统计、开始时间与端口。
输入参数：_ device: TrayDevice
返回值与错误：Void；不抛错。
实现流程：源码 L389–L394 顺序：<code>private func publishCapture(_ device: TrayDevice) {；guard device === activeDevice else { return }；panel.model.captureStats = device.captureStats；panel.model.captureStartedAt = device.captureStartedAt；panel.model.capturePort = device.capturePort</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.clearCapture(_:id:)#method#private func clearCapture(_ device: TrayDevice, id: UUID)</code>；<code>src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#TrayController.startCapture(_:)#method#func startCapture(_ port: Int)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：panel.model.captureStats = device.captureStats；panel.model.captureStartedAt = device.captureStartedAt；panel.model.capturePort = device.capturePort
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard device === activeDevice else { return }
算法及性能：O(1) 更新当前活动设备的三个面板字段。
需求及验证证据：需求编号 R-11；未找到本实现体直接测试；本轮未执行测试或构建。
