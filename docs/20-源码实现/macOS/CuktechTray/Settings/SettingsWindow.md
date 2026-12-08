# SettingsWindow.swift 实现说明

源码：src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift；源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。

本页覆盖 89 个当前索引实现体。

## 文件职责与数据流

SettingsModel 先本地乐观更新，再把 SettingsAction 交给 SettingsController。控制器弱引用当前 DeviceSession，用 bindingID 避免旧会话结果覆盖新设备；写入完成后回读实际设置。SettingsView 组织本机显示、定时关闭与设备设置。

## 实现体

<a id="sym-settingswindow-settingsaction-name-getter-sig1"></a>
### <code>SettingsAction.name</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsAction.name#getter#var name: String { get }
完整签名：<code>var name: String { get }</code>；起止行：21–32；访问级别：internal；所属类型/上下文：SettingsAction。
功能与设计目的：按枚举 case 生成日志名称；协议与倒计时动作拼接端口名和能力/操作标签。
输入参数：无显式参数；读取实例状态。
返回值与错误：String；不抛错。
实现流程：源码 L21–L32 顺序：<code>var name: String {；switch self {；case .reload: return &quot;读取设置&quot;；…；case .protocolCap(let p, let c, _): return &quot;\(PortData.portName(p)) \(c.label)&quot;；case .countdown(let p, _): return &quot;\(PortData.portName(p)) 定时断电&quot;</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：switch self {；case .reload: return &quot;读取设置&quot;；case .screenTimeout: return &quot;息屏时间&quot;
算法及性能：按 case 分派，O(1)；端口名转换由 PortData.portName 完成。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-reload-method-sig1"></a>
### <code>SettingsModel.reload()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.reload()#method#func reload()
完整签名：<code>func reload()</code>；起止行：47–52；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：阻止并发重复读取，置 loading、清 error，再由 onAction 发出 reload。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：源码 L47–L52 顺序：<code>func reload() {；guard !loading else { return }；loading = true；error = nil；onAction?(.reload)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：loading = true；error = nil
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard !loading else { return }
算法及性能：O(1) 状态更新与回调派发；设备回读异步执行。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setscreentimeout-method-sig1"></a>
### <code>SettingsModel.setScreenTimeout(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setScreenTimeout(_:)#method#func setScreenTimeout(_ v: Int)
完整签名：<code>func setScreenTimeout(_ v: Int)</code>；起止行：57–60；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：先更新本机 settings.screenTimeout，再发送对应设备写入动作。
输入参数：_ v: Int
返回值与错误：Void；不抛错。
实现流程：源码 L57–L60 顺序：<code>func setScreenTimeout(_ v: Int) {；settings.screenTimeout = v；onAction?(.screenTimeout(v))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：settings.screenTimeout = v
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 字段赋值和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setidlescreenoff-method-sig1"></a>
### <code>SettingsModel.setIdleScreenOff(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setIdleScreenOff(_:)#method#func setIdleScreenOff(_ on: Bool)
完整签名：<code>func setIdleScreenOff(_ on: Bool)</code>；起止行：62–65；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：先更新本机 settings.idleScreenOff，再发送设备写入动作。
输入参数：_ on: Bool
返回值与错误：Void；不抛错。
实现流程：源码 L62–L65 顺序：<code>func setIdleScreenOff(_ on: Bool) {；settings.idleScreenOff = on；onAction?(.idleScreenOff(on))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：settings.idleScreenOff = on
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 字段赋值和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setscreenlock-method-sig1"></a>
### <code>SettingsModel.setScreenLock(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setScreenLock(_:)#method#func setScreenLock(_ on: Bool)
完整签名：<code>func setScreenLock(_ on: Bool)</code>；起止行：67–70；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：先更新本机 settings.screenLock，再发送设备写入动作。
输入参数：_ on: Bool
返回值与错误：Void；不抛错。
实现流程：源码 L67–L70 顺序：<code>func setScreenLock(_ on: Bool) {；settings.screenLock = on；onAction?(.screenLock(on))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：settings.screenLock = on
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 字段赋值和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setusblowcurrent-method-sig1"></a>
### <code>SettingsModel.setUSBLowCurrent(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setUSBLowCurrent(_:)#method#func setUSBLowCurrent(_ on: Bool)
完整签名：<code>func setUSBLowCurrent(_ on: Bool)</code>；起止行：72–75；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：先更新本机 settings.usbALowCurrent，再发送设备写入动作。
输入参数：_ on: Bool
返回值与错误：Void；不抛错。
实现流程：源码 L72–L75 顺序：<code>func setUSBLowCurrent(_ on: Bool) {；settings.usbALowCurrent = on；onAction?(.usbALowCurrent(on))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：settings.usbALowCurrent = on
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 字段赋值和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setlanguage-method-sig1"></a>
### <code>SettingsModel.setLanguage(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setLanguage(_:)#method#func setLanguage(_ v: Int)
完整签名：<code>func setLanguage(_ v: Int)</code>；起止行：77–80；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：先更新本机 settings.language，再发送设备写入动作。
输入参数：_ v: Int
返回值与错误：Void；不抛错。
实现流程：源码 L77–L80 顺序：<code>func setLanguage(_ v: Int) {；settings.language = v；onAction?(.language(v))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：settings.language = v
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 字段赋值和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setprotocol-port-cap-on-method-sig1"></a>
### <code>SettingsModel.setProtocol(port:cap:on:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setProtocol(port:cap:on:)#method#func setProtocol(port: Int, cap: ProtocolCap, on: Bool)
完整签名：<code>func setProtocol(port: Int, cap: ProtocolCap, on: Bool)</code>；起止行：83–89；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：取得协议位掩码和能力位后按位设置或清除该位，再发送设备写入动作。
输入参数：port: Int, cap: ProtocolCap, on: Bool
返回值与错误：Void；不抛错。
实现流程：源码 L83–L89 顺序：<code>func setProtocol(port: Int, cap: ProtocolCap, on: Bool) {；if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {；let mask = UInt32(1) &lt;&lt; bit；settings.protocolFlags = on ? (flags | mask) : (flags &amp; ~mask)；onAction?(.protocolCap(port: port, cap: cap, on: on))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {；let mask = UInt32(1) &lt;&lt; bit；settings.protocolFlags = on ? (flags | mask) : (flags &amp; ~mask)
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {
算法及性能：O(1) 位运算和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsmodel-setcountdown-port-minutes-method-sig1"></a>
### <code>SettingsModel.setCountdown(port:minutes:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsModel.setCountdown(port:minutes:)#method#func setCountdown(port: Int, minutes: Int)
完整签名：<code>func setCountdown(port: Int, minutes: Int)</code>；起止行：91–94；访问级别：internal；所属类型/上下文：SettingsModel。
功能与设计目的：端口在1至4时更新对应倒计时槽位；随后发出写入动作。
输入参数：port: Int, minutes: Int
返回值与错误：Void；不抛错。
实现流程：源码 L91–L94 顺序：<code>func setCountdown(port: Int, minutes: Int) {；if port &gt;= 1 &amp;&amp; port &lt;= 4 { settings.countdowns[port - 1] = minutes }；onAction?(.countdown(port: port, minutes: minutes))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if port &gt;= 1 &amp;&amp; port &lt;= 4 { settings.countdowns[port - 1] = minutes }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if port &gt;= 1 &amp;&amp; port &lt;= 4 { settings.countdowns[port - 1] = minutes }
算法及性能：O(1) 范围判断、槽位赋值和回调派发。
需求及验证证据：需求编号 R-08；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-s-getter-sig1"></a>
### <code>SettingsView.s</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.s#getter#private var s: DeviceSettings { get }
完整签名：<code>private var s: DeviceSettings { get }</code>；起止行：105–105；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：只读访问 model.settings，供设置分区复用。
输入参数：无显式参数；读取实例状态。
返回值与错误：DeviceSettings；不抛错。
实现流程：源码 L105–L105 顺序：<code>private var s: DeviceSettings { model.settings }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：小型 DeviceSettings 读取；端口数组长度固定为四。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-enabled-getter-sig1"></a>
### <code>SettingsView.enabled</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.enabled#getter#private var enabled: Bool { get }
完整签名：<code>private var enabled: Bool { get }</code>；起止行：106–106；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：仅当已连接且没有加载/写入时允许设备设置控件交互。
输入参数：无显式参数；读取实例状态。
返回值与错误：Bool；不抛错。
实现流程：源码 L106–L106 顺序：<code>private var enabled: Bool { model.connected &amp;&amp; !model.busy &amp;&amp; !model.loading }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 三项状态判断。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-body-getter-sig1"></a>
### <code>SettingsView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body#getter#var body: some View { get }
完整签名：<code>var body: some View { get }</code>；起止行：108–165；访问级别：internal；所属类型/上下文：SettingsView。
功能与设计目的：组装窗口标题、滚动内容和底部操作；设备地址为空时隐藏设备定时和设备控制分区。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：先构建 header；滚动区显示本机显示选择；有设备地址时显示 ClockScheduleView 和四个设备设置分区；底部放关闭按钮。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；框架动态调用：SwiftUI 在窗口首次呈现及观察到关联状态变化时读取该 body。；位置见语法字段。
状态与副作用：源码可见写入/调用：get: { panel.classicDeviceView }, set: { panel.setClassicDeviceView($0) }；if let address = model.deviceAddress {
并发及生命周期：同步 SwiftUI body 求值；model 的 @Published/ObservedObject 与 view state 改变后由 SwiftUI 重新求值，不在 body 内创建任务。
边界条件：if let address = model.deviceAddress {
算法及性能：构造固定设置窗口层级；四口列表固定四项，选项列表按枚举规模增长，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)
完整签名：<code>closure()</code>；起止行：109–158；访问级别：internal；所属类型/上下文：SettingsView.body。
功能与设计目的：组装标题、滚动内容、底部操作和窗口外观。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L109–L158 顺序：<code>VStack(alignment: .leading, spacing: 0) {；header；.padding(.horizontal, 20)；…；.padding(.horizontal, 20)；.padding(.vertical, 12)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack#closure#closure()#callsite#HStack</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview#closure#closure()#callsite#ScrollView</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：if let address = model.deviceAddress {
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body#getter#var body: some View { get }</code>。
语法位置：VStack(alignment: .leading, spacing: 0)；源码定位 L109–L158。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview#closure#closure()#callsite#ScrollView
完整签名：<code>closure()</code>；起止行：115–144；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0。
功能与设计目的：按设备地址是否存在显示本机显示、定时关闭与设备设置。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L115–L144 顺序：<code>ScrollView {；VStack(alignment: .leading, spacing: 20) {；section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {；…；miscSection；.padding(20)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：if let address = model.deviceAddress {
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>。
语法位置：ScrollView；源码定位 L115–L144。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)
完整签名：<code>closure()</code>；起止行：116–142；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview。
功能与设计目的：组合展示模式卡片、定时任务卡片和设备设置分区。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L116–L142 顺序：<code>VStack(alignment: .leading, spacing: 20) {；section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {；Picker(&quot;设备展示&quot;, selection: Binding(；…；timerSection；miscSection</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview#closure#closure()#callsite#ScrollView</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle-mac-cukcontrol#closure#closure()#callsite#section(&quot;本机定时关闭&quot;, subtitle: &quot;无需联网。Mac 须保持唤醒且 CukControl 运行；错过两小时内补执行，设备断连最多等五分钟；指令失败不重试。已发送的关电指令无法撤回。&quot;) {</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：if let address = model.deviceAddress {
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview#closure#closure()#callsite#ScrollView</code>。
语法位置：VStack(alignment: .leading, spacing: 20)；源码定位 L116–L142。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-section-subtitle-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section("本机显示", subtitle: "仅保存在本机 · 离线可用") {
完整签名：<code>closure()</code>；起止行：117–127；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：构建本机显示卡片，选择三维或经典平面。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L117–L127 顺序：<code>section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {；Picker(&quot;设备展示&quot;, selection: Binding(；get: { panel.classicDeviceView }, set: { panel.setClassicDeviceView($0) }；…；.labelsHidden()；.controlSize(.large)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@get#closure#closure()#callsite#get:</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@get-panel-classicdeviceview-set#closure#closure($0)#callsite#get: { panel.classicDeviceView }, set:</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@unresolved-callsite#closure#closure()#callsite#))</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：section("本机显示", subtitle: "仅保存在本机 · 离线可用") {；源码定位 L117–L127。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-section-subtitle-closure-get-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@get</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@get#closure#closure()#callsite#get:
完整签名：<code>closure()</code>；起止行：119–119；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle。
功能与设计目的：Binding setter调用 panel.setClassicDeviceView(newValue)。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：返回 panel.classicDeviceView，或将 Picker 新 Bool 交给 panel.setClassicDeviceView。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 读取或写入对应 Binding 时调用。；位置见语法字段。
状态与副作用：读取模式/开关值，或将新值交给设置回调。
并发及生命周期：同步 Binding 回调。
边界条件：源码范围无独立条件分支。
算法及性能：一次读取或回调，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>。
语法位置：get:；源码定位 L119–L119。
触发条件：SwiftUI 读取或写入对应 Binding 时调用。
捕获值：读取 panel 或父函数提供的 value/set。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-section-subtitle-closure-get-panel-classicdeviceview-set-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@get-panel-classicdeviceview-set</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@get-panel-classicdeviceview-set#closure#closure($0)#callsite#get: { panel.classicDeviceView }, set:
完整签名：<code>closure($0)</code>；起止行：119–119；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle。
功能与设计目的：Binding getter读取 panel.classicDeviceView。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：返回 panel.classicDeviceView，或将 Picker 新 Bool 交给 panel.setClassicDeviceView。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 读取或写入对应 Binding 时调用。；位置见语法字段。
状态与副作用：读取模式/开关值，或将新值交给设置回调。
并发及生命周期：同步 Binding 回调。
边界条件：源码范围无独立条件分支。
算法及性能：一次读取或回调，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>。
语法位置：get: { panel.classicDeviceView }, set:；源码定位 L119–L119。
触发条件：SwiftUI 读取或写入对应 Binding 时调用。
捕获值：读取 panel 或父函数提供的 value/set。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-section-subtitle-closure-unresolved-callsite-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@unresolved-callsite</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle.closure@unresolved-callsite#closure#closure()#callsite#))
完整签名：<code>closure()</code>；起止行：120–123；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle。
功能与设计目的：提供三维与经典平面两个 Picker 选项。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L120–L123 顺序：<code>)) {；Text(&quot;三维&quot;).tag(false)；Text(&quot;经典平面&quot;).tag(true)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle#closure#closure()#callsite#section(&quot;本机显示&quot;, subtitle: &quot;仅保存在本机 · 离线可用&quot;) {</code>。
语法位置：))；源码定位 L120–L123。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-section-subtitle-mac-cukcontrol-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle-mac-cukcontrol</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@section-subtitle-mac-cukcontrol#closure#closure()#callsite#section("本机定时关闭", subtitle: "无需联网。Mac 须保持唤醒且 CukControl 运行；错过两小时内补执行，设备断连最多等五分钟；指令失败不重试。已发送的关电指令无法撤回。") {
完整签名：<code>closure()</code>；起止行：129–131；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：设备地址存在时显示对应设备的本机定时关闭规则。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L129–L131 顺序：<code>section(&quot;本机定时关闭&quot;, subtitle: &quot;无需联网。Mac 须保持唤醒且 CukControl 运行；错过两小时内补执行，设备断连最多等五分钟；指令失败不重试。已发送的关电指令无法撤回。&quot;) {；ClockScheduleView(schedule: schedule, device: address).id(address)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：section("本机定时关闭", subtitle: "无需联网。Mac 须保持唤醒且 CukControl 运行；错过两小时内补执行，设备断连最多等五分钟；指令失败不重试。已发送的关电指令无法撤回。") {；源码定位 L129–L131。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-scrollview-closure-vstack-alignment-leading-spacing-20-closure-hstack-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20.closure@hstack#closure#closure()#callsite#HStack
完整签名：<code>closure()</code>；起止行：132–136；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20。
功能与设计目的：排列设备设置标题与直接写入充电器的说明。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L132–L136 顺序：<code>HStack {；Text(&quot;设备设置&quot;).font(Theme.large.weight(.semibold))；Spacer()；Text(&quot;直接写入充电器&quot;).font(Theme.small).foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@scrollview.closure@vstack-alignment-leading-spacing-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: 20)</code>。
语法位置：HStack；源码定位 L132–L136。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-body-closure-vstack-alignment-leading-spacing-0-closure-hstack-closure-sig1"></a>
### <code>SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0.closure@hstack#closure#closure()#callsite#HStack
完整签名：<code>closure()</code>；起止行：147–155；访问级别：internal；所属类型/上下文：SettingsView.body.closure@vstack-alignment-leading-spacing-0。
功能与设计目的：排列即时生效提示与关闭按钮。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L147–L155 顺序：<code>HStack {；Text(&quot;设置即时生效，无需另行保存&quot;)；.font(Theme.small).foregroundStyle(.secondary)；…；.buttonStyle(.bordered)；.controlSize(.regular)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.body.closure@vstack-alignment-leading-spacing-0；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body.closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>。
语法位置：HStack；源码定位 L147–L155。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-header-getter-sig1"></a>
### <code>SettingsView.header</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header#getter#private var header: some View { get }
完整签名：<code>private var header: some View { get }</code>；起止行：167–186；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：显示连接状态、设备标签、重新读取入口和状态文本。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L167–L186 顺序：<code>private var header: some View {；HStack(spacing: 12) {；Image(nsImage: NSApp.applicationIconImage)；…；reloadButton；statusLine</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定数量子视图，O(1) 构造。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-header-closure-hstack-spacing-12-closure-sig1"></a>
### <code>SettingsView.header.closure@hstack-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)
完整签名：<code>closure()</code>；起止行：168–185；访问级别：private；所属类型/上下文：SettingsView.header。
功能与设计目的：构建设备设置标题栏、连接状态、设备名和读取状态。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L168–L185 顺序：<code>HStack(spacing: 12) {；Image(nsImage: NSApp.applicationIconImage)；.resizable()；…；reloadButton；statusLine</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header#getter#private var header: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.header；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header#getter#private var header: some View { get }</code>。
语法位置：HStack(spacing: 12)；源码定位 L168–L185。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-header-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-7-closure-sig1"></a>
### <code>SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)
完整签名：<code>closure()</code>；起止行：174–184；访问级别：private；所属类型/上下文：SettingsView.header.closure@hstack-spacing-12。
功能与设计目的：显示连接圆点、设备标签、重新读取按钮和状态行。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L174–L184 顺序：<code>VStack(alignment: .leading, spacing: 7) {；HStack(spacing: 7) {；Circle().fill(model.connected ? Color.green : Color.secondary)；…；reloadButton；statusLine</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7.closure@hstack-spacing-7#closure#closure()#callsite#HStack(spacing: 7)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.header.closure@hstack-spacing-12；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12#closure#closure()#callsite#HStack(spacing: 12)</code>。
语法位置：VStack(alignment: .leading, spacing: 7)；源码定位 L174–L184。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-header-closure-hstack-spacing-12-closure-vstack-alignment-leading-spacing-7-closure-hstack-spacing-7-closure-sig1"></a>
### <code>SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7.closure@hstack-spacing-7</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7.closure@hstack-spacing-7#closure#closure()#callsite#HStack(spacing: 7)
完整签名：<code>closure()</code>；起止行：175–182；访问级别：private；所属类型/上下文：SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7。
功能与设计目的：排列连接圆点、设备名与重新读取按钮。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L175–L182 顺序：<code>HStack(spacing: 7) {；Circle().fill(model.connected ? Color.green : Color.secondary)；.frame(width: 7, height: 7)；…；Spacer()；reloadButton</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.header.closure@hstack-spacing-12.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>。
语法位置：HStack(spacing: 7)；源码定位 L175–L182。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-reloadbutton-getter-sig1"></a>
### <code>SettingsView.reloadButton</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton#getter#private var reloadButton: some View { get }
完整签名：<code>private var reloadButton: some View { get }</code>；起止行：188–196；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：提供重新读取动作；断连、忙碌或读取中时禁用。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L188–L196 顺序：<code>private var reloadButton: some View {；Button { model.reload() } label: {；Label(&quot;重新读取&quot;, systemImage: &quot;arrow.clockwise&quot;)；…；.help(&quot;重新从设备读一遍设置&quot;)；.accessibilityLabel(&quot;重新读取设备设置&quot;)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton.closure@button-model-reload-label#closure#closure()#callsite#Button { model.reload() } label:</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定按钮构造，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-reloadbutton-closure-button-closure-sig1"></a>
### <code>SettingsView.reloadButton.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton.closure@button#closure#closure()#callsite#Button
完整签名：<code>closure()</code>；起止行：189–189；访问级别：internal；所属类型/上下文：SettingsView。
功能与设计目的：重新读取按钮 action 调用 model.reload()。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：源码 L189–L189 顺序：<code>Button { model.reload() } label: {</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.reloadButton；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton#getter#private var reloadButton: some View { get }</code>。
语法位置：Button；源码定位 L189–L189。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-reloadbutton-closure-button-model-reload-label-closure-sig1"></a>
### <code>SettingsView.reloadButton.closure@button-model-reload-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton.closure@button-model-reload-label#closure#closure()#callsite#Button { model.reload() } label:
完整签名：<code>closure()</code>；起止行：189–191；访问级别：private；所属类型/上下文：SettingsView.reloadButton。
功能与设计目的：生成重新读取按钮文字和刷新图标。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L189–L191 顺序：<code>Button { model.reload() } label: {；Label(&quot;重新读取&quot;, systemImage: &quot;arrow.clockwise&quot;)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton#getter#private var reloadButton: some View { get }</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.reloadButton；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.reloadButton#getter#private var reloadButton: some View { get }</code>。
语法位置：Button { model.reload() } label:；源码定位 L189–L191。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-section-method-sig1"></a>
### <code>SettingsView.section</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View
完整签名：<code>private func section&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；起止行：201–223；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：复用卡片布局，呈现标题、副标题和调用方提供的控件内容。
输入参数：_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C
返回值与错误：C) -> some View；不抛错。
实现流程：源码 L201–L223 顺序：<code>private func section&lt;C: View&gt;(_ title: String, subtitle: String? = nil,；@ViewBuilder content: () -&gt; C) -&gt; some View {；VStack(alignment: .leading, spacing: 9) {；…；in: RoundedRectangle(cornerRadius: 10))；.overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.body#getter#var body: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection#getter#private var miscSection: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection#getter#private var screenSection: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection#getter#private var timerSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9#closure#closure()#callsite#VStack(alignment: .leading, spacing: 9)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：private func section&lt;C: View&gt;(_ title: String, subtitle: String? = nil,
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let subtitle {
算法及性能：固定容器加传入内容构造，O(1) 自身工作。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-section-closure-vstack-alignment-leading-spacing-9-closure-sig1"></a>
### <code>SettingsView.section.closure@vstack-alignment-leading-spacing-9</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9#closure#closure()#callsite#VStack(alignment: .leading, spacing: 9)
完整签名：<code>closure()</code>；起止行：203–222；访问级别：private；所属类型/上下文：SettingsView.section。
功能与设计目的：按标题、副标题和内容构建设置卡片。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L203–L222 顺序：<code>VStack(alignment: .leading, spacing: 9) {；VStack(alignment: .leading, spacing: 5) {；Text(title)；…；in: RoundedRectangle(cornerRadius: 10))；.overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：if let subtitle {
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>。
语法位置：VStack(alignment: .leading, spacing: 9)；源码定位 L203–L222。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-section-closure-vstack-alignment-leading-spacing-9-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
### <code>SettingsView.section.closure@vstack-alignment-leading-spacing-9.closure@vstack-alignment-leading-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)
完整签名：<code>closure()</code>；起止行：204–213；访问级别：private；所属类型/上下文：SettingsView.section.closure@vstack-alignment-leading-spacing-9。
功能与设计目的：显示标题及可选副标题。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L204–L213 顺序：<code>VStack(alignment: .leading, spacing: 5) {；Text(title)；.font(Theme.medium.weight(.semibold))；…；.font(Theme.small)；.foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9#closure#closure()#callsite#VStack(alignment: .leading, spacing: 9)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：if let subtitle {
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.section.closure@vstack-alignment-leading-spacing-9；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9#closure#closure()#callsite#VStack(alignment: .leading, spacing: 9)</code>。
语法位置：VStack(alignment: .leading, spacing: 5)；源码定位 L204–L213。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-section-closure-vstack-alignment-leading-spacing-9-closure-vstack-alignment-leading-spacing-14-closure-sig1"></a>
### <code>SettingsView.section.closure@vstack-alignment-leading-spacing-9.closure@vstack-alignment-leading-spacing-14</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9.closure@vstack-alignment-leading-spacing-14#closure#closure()#callsite#VStack(alignment: .leading, spacing: 14)
完整签名：<code>closure()</code>；起止行：214–216；访问级别：private；所属类型/上下文：SettingsView.section.closure@vstack-alignment-leading-spacing-9。
功能与设计目的：为卡片内容添加内边距、背景和边框。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L214–L216 顺序：<code>VStack(alignment: .leading, spacing: 14) {；content()</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9#closure#closure()#callsite#VStack(alignment: .leading, spacing: 9)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.section.closure@vstack-alignment-leading-spacing-9；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section.closure@vstack-alignment-leading-spacing-9#closure#closure()#callsite#VStack(alignment: .leading, spacing: 9)</code>。
语法位置：VStack(alignment: .leading, spacing: 14)；源码定位 L214–L216。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-getter-sig1"></a>
### <code>SettingsView.screenSection</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection#getter#private var screenSection: some View { get }
完整签名：<code>private var screenSection: some View { get }</code>；起止行：225–251；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：组合息屏时长、空闲息屏和屏幕方向锁三项设备设置。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L225–L251 顺序：<code>private var screenSection: some View {；section(&quot;屏幕&quot;) {；VStack(alignment: .leading, spacing: 5) {；…；value: s.screenLock, enabled: enabled &amp;&amp; s.screenLock != nil) {；model.setScreenLock($0)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:)#method#private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -&gt; Void) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:)#method#private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -&gt; Void) -&gt; some View</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：model.setScreenTimeout(item.rawValue)；model.setIdleScreenOff($0)；model.setScreenLock($0)
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：switchRow(&quot;空闲息屏&quot;, hint: &quot;没插设备时自动灭屏&quot;,；switchRow(&quot;屏幕方向锁&quot;, hint: &quot;锁住当前朝向，转动机身不翻转&quot;,
算法及性能：时长芯片遍历 ScreenTimeout.allCases；另有两条固定开关行。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section("屏幕") {
完整签名：<code>closure()</code>；起止行：226–250；访问级别：private；所属类型/上下文：SettingsView.screenSection。
功能与设计目的：组织息屏时间、空闲息屏和方向锁控件。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L226–L250 顺序：<code>section(&quot;屏幕&quot;) {；VStack(alignment: .leading, spacing: 5) {；Text(&quot;息屏时间&quot;)；…；value: s.screenLock, enabled: enabled &amp;&amp; s.screenLock != nil) {；model.setScreenLock($0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection#getter#private var screenSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@value-s-idlescreenoff-enabled-enabled-s-idlescreenoff-nil#closure#closure($0)#callsite#value: s.idleScreenOff, enabled: enabled &amp;&amp; s.idleScreenOff != nil)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@value-s-screenlock-enabled-enabled-s-screenlock-nil#closure#closure($0)#callsite#value: s.screenLock, enabled: enabled &amp;&amp; s.screenLock != nil)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：switchRow(&quot;空闲息屏&quot;, hint: &quot;没插设备时自动灭屏&quot;,；switchRow(&quot;屏幕方向锁&quot;, hint: &quot;锁住当前朝向，转动机身不翻转&quot;,
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection#getter#private var screenSection: some View { get }</code>。
语法位置：section("屏幕") {；源码定位 L226–L250。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)
完整签名：<code>closure()</code>；起止行：227–241；访问级别：private；所属类型/上下文：SettingsView.screenSection.closure@section。
功能与设计目的：排列屏幕设置标题、时长芯片与开关行。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L227–L241 顺序：<code>VStack(alignment: .leading, spacing: 5) {；Text(&quot;息屏时间&quot;)；.font(Theme.medium)；…；model.setScreenTimeout(item.rawValue)；Spacer(minLength: 0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection.closure@section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>。
语法位置：VStack(alignment: .leading, spacing: 5)；源码定位 L227–L241。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-vstack-alignment-leading-spacing-5-closure-hstack-spacing-5-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)
完整签名：<code>closure()</code>；起止行：231–240；访问级别：private；所属类型/上下文：SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5。
功能与设计目的：按 ScreenTimeout.allCases 生成时长芯片并反映读回值。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L231–L240 顺序：<code>HStack(spacing: 5) {；ForEach(ScreenTimeout.allCases, id: \.rawValue) { item in；chip(item.label,；…；model.setScreenTimeout(item.rawValue)；Spacer(minLength: 0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue#closure#closure(item)#callsite#ForEach(ScreenTimeout.allCases, id: \.rawValue)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>。
语法位置：HStack(spacing: 5)；源码定位 L231–L240。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-vstack-alignment-leading-spacing-5-closure-hstack-spacing-5-closure-foreach-screentimeout-allcases-id-rawvalue-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue#closure#closure(item)#callsite#ForEach(ScreenTimeout.allCases, id: \.rawValue)
完整签名：<code>closure(item)</code>；起止行：232–238；访问级别：private；所属类型/上下文：SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5。
功能与设计目的：为每个 ScreenTimeout 生成一枚 rawValue 标识芯片。
输入参数：item
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L232–L238 顺序：<code>ForEach(ScreenTimeout.allCases, id: \.rawValue) { item in；chip(item.label,；on: s.screenTimeout == item.rawValue,；enabled: enabled &amp;&amp; s.screenTimeout != nil) {；model.setScreenTimeout(item.rawValue)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue.closure@enabled-enabled-s-screentimeout-nil#closure#closure()#callsite#enabled: enabled &amp;&amp; s.screenTimeout != nil)</code>；框架动态调用：SwiftUI 按 ForEach 当前选项或端口生成内容。；位置见语法字段。
状态与副作用：读取设置并构造行；变更由独立 action 执行。
并发及生命周期：同步 SwiftUI 构建。
边界条件：源码范围无独立条件分支。
算法及性能：随枚举项/协议能力数增长；端口数固定四项，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>。
语法位置：ForEach(ScreenTimeout.allCases, id: \.rawValue)；源码定位 L232–L238。
触发条件：SwiftUI 按 ForEach 当前选项或端口生成内容。
捕获值：读取当前 item、port 或 cap。
输入输出与状态变化：输入 item；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-vstack-alignment-leading-spacing-5-closure-hstack-spacing-5-closure-foreach-screentimeout-allcases-id-rawvalue-closure-enabled-enabled-s-screentimeout-nil-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue.closure@enabled-enabled-s-screentimeout-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue.closure@enabled-enabled-s-screentimeout-nil#closure#closure()#callsite#enabled: enabled && s.screenTimeout != nil)
完整签名：<code>closure()</code>；起止行：235–237；访问级别：private；所属类型/上下文：SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue。
功能与设计目的：点击息屏时长芯片时将 item.rawValue 传给 model.setScreenTimeout。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L235–L237 顺序：<code>enabled: enabled &amp;&amp; s.screenTimeout != nil) {；model.setScreenTimeout(item.rawValue)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue#closure#closure(item)#callsite#ForEach(ScreenTimeout.allCases, id: \.rawValue)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@vstack-alignment-leading-spacing-5.closure@hstack-spacing-5.closure@foreach-screentimeout-allcases-id-rawvalue#closure#closure(item)#callsite#ForEach(ScreenTimeout.allCases, id: \.rawValue)</code>。
语法位置：enabled: enabled && s.screenTimeout != nil)；源码定位 L235–L237。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-value-s-idlescreenoff-enabled-enabled-s-idlescreenoff-nil-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section.closure@value-s-idlescreenoff-enabled-enabled-s-idlescreenoff-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@value-s-idlescreenoff-enabled-enabled-s-idlescreenoff-nil#closure#closure($0)#callsite#value: s.idleScreenOff, enabled: enabled && s.idleScreenOff != nil)
完整签名：<code>closure($0)</code>；起止行：243–245；访问级别：private；所属类型/上下文：SettingsView.screenSection.closure@section。
功能与设计目的：把空闲息屏 Bool 传给 model.setIdleScreenOff。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L243–L245 顺序：<code>value: s.idleScreenOff, enabled: enabled &amp;&amp; s.idleScreenOff != nil) {；model.setIdleScreenOff($0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection.closure@section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>。
语法位置：value: s.idleScreenOff, enabled: enabled && s.idleScreenOff != nil)；源码定位 L243–L245。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-screensection-closure-section-closure-value-s-screenlock-enabled-enabled-s-screenlock-nil-closure-sig1"></a>
### <code>SettingsView.screenSection.closure@section.closure@value-s-screenlock-enabled-enabled-s-screenlock-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section.closure@value-s-screenlock-enabled-enabled-s-screenlock-nil#closure#closure($0)#callsite#value: s.screenLock, enabled: enabled && s.screenLock != nil)
完整签名：<code>closure($0)</code>；起止行：247–249；访问级别：private；所属类型/上下文：SettingsView.screenSection.closure@section。
功能与设计目的：把方向锁 Bool 传给 model.setScreenLock。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L247–L249 顺序：<code>value: s.screenLock, enabled: enabled &amp;&amp; s.screenLock != nil) {；model.setScreenLock($0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.screenSection.closure@section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection.closure@section#closure#closure()#callsite#section(&quot;屏幕&quot;) {</code>。
语法位置：value: s.screenLock, enabled: enabled && s.screenLock != nil)；源码定位 L247–L249。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-powersection-getter-sig1"></a>
### <code>SettingsView.powerSection</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }
完整签名：<code>private var powerSection: some View { get }</code>；起止行：253–285；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：组合 USB-A 小电流开关与四个端口各自支持的快充协议开关。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L253–L285 顺序：<code>private var powerSection: some View {；section(&quot;供电&quot;) {；switchRow(&quot;USB-A 小电流&quot;, hint: &quot;给耳机、手表这类要小电流的设备供电&quot;,；…；enabled: enabled &amp;&amp; on != nil) {；model.setProtocol(port: port, cap: cap, on: !(on ?? false))</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.available(onPort:)#method#public static func available(onPort port: Int) -&gt; [ProtocolCap]</code>；<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:)#method#private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -&gt; Void) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section(&quot;供电&quot;) {</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:)#method#private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -&gt; Void) -&gt; some View</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：model.setUSBLowCurrent($0)；let on = s.protocolOn(cap, port: port)；model.setProtocol(port: port, cap: cap, on: !(on ?? false))
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：switchRow(&quot;USB-A 小电流&quot;, hint: &quot;给耳机、手表这类要小电流的设备供电&quot;,
算法及性能：四端口固定遍历，各端口协议数量由 ProtocolCap.available 决定。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-sig1"></a>
### <code>SettingsView.powerSection.closure@section</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section("供电") {
完整签名：<code>closure()</code>；起止行：254–284；访问级别：private；所属类型/上下文：SettingsView.powerSection。
功能与设计目的：组织 USB-A 小电流及四口快充协议显示和控制。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L254–L284 顺序：<code>section(&quot;供电&quot;) {；switchRow(&quot;USB-A 小电流&quot;, hint: &quot;给耳机、手表这类要小电流的设备供电&quot;,；value: s.usbALowCurrent, enabled: enabled &amp;&amp; s.usbALowCurrent != nil) {；…；enabled: enabled &amp;&amp; on != nil) {；model.setProtocol(port: port, cap: cap, on: !(on ?? false))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.available(onPort:)#method#public static func available(onPort port: Int) -&gt; [ProtocolCap]</code>；<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@value-s-usbalowcurrent-enabled-enabled-s-usbalowcurrent-nil#closure#closure($0)#callsite#value: s.usbALowCurrent, enabled: enabled &amp;&amp; s.usbALowCurrent != nil)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：switchRow(&quot;USB-A 小电流&quot;, hint: &quot;给耳机、手表这类要小电流的设备供电&quot;,
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.powerSection；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }</code>。
语法位置：section("供电") {；源码定位 L254–L284。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-value-s-usbalowcurrent-enabled-enabled-s-usbalowcurrent-nil-closure-sig1"></a>
### <code>SettingsView.powerSection.closure@section.closure@value-s-usbalowcurrent-enabled-enabled-s-usbalowcurrent-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@value-s-usbalowcurrent-enabled-enabled-s-usbalowcurrent-nil#closure#closure($0)#callsite#value: s.usbALowCurrent, enabled: enabled && s.usbALowCurrent != nil)
完整签名：<code>closure($0)</code>；起止行：256–258；访问级别：private；所属类型/上下文：SettingsView.powerSection.closure@section。
功能与设计目的：把 USB-A 小电流 Bool 传给 model.setUSBLowCurrent。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L256–L258 顺序：<code>value: s.usbALowCurrent, enabled: enabled &amp;&amp; s.usbALowCurrent != nil) {；model.setUSBLowCurrent($0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section(&quot;供电&quot;) {</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.powerSection.closure@section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section(&quot;供电&quot;) {</code>。
语法位置：value: s.usbALowCurrent, enabled: enabled && s.usbALowCurrent != nil)；源码定位 L256–L258。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-sig1"></a>
### <code>SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)
完整签名：<code>closure(port)</code>；起止行：263–283；访问级别：private；所属类型/上下文：SettingsView.powerSection.closure@section。
功能与设计目的：遍历四个端口，展示协商协议和各口支持的协议能力。
输入参数：port
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L263–L283 顺序：<code>ForEach(1...4, id: \.self) { port in；HStack(spacing: 5) {；Text(PortData.portName(port))；…；enabled: enabled &amp;&amp; on != nil) {；model.setProtocol(port: port, cap: cap, on: !(on ?? false))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section(&quot;供电&quot;) {</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.available(onPort:)#method#public static func available(onPort port: Int) -&gt; [ProtocolCap]</code>；<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>；框架动态调用：SwiftUI 按 ForEach 当前选项或端口生成内容。；位置见语法字段。
状态与副作用：读取设置并构造行；变更由独立 action 执行。
并发及生命周期：同步 SwiftUI 构建。
边界条件：源码范围无独立条件分支。
算法及性能：随枚举项/协议能力数增长；端口数固定四项，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.powerSection.closure@section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section#closure#closure()#callsite#section(&quot;供电&quot;) {</code>。
语法位置：ForEach(1...4, id: \.self)；源码定位 L263–L283。
触发条件：SwiftUI 按 ForEach 当前选项或端口生成内容。
捕获值：读取当前 item、port 或 cap。
输入输出与状态变化：输入 port；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-hstack-spacing-5-closure-sig1"></a>
### <code>SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)
完整签名：<code>closure()</code>；起止行：264–282；访问级别：private；所属类型/上下文：SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self。
功能与设计目的：构造端口行，排列端口名、当前协议与协议芯片。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L264–L282 顺序：<code>HStack(spacing: 5) {；Text(PortData.portName(port))；.font(Theme.medium.weight(.medium))；…；enabled: enabled &amp;&amp; on != nil) {；model.setProtocol(port: port, cap: cap, on: !(on ?? false))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#ProtocolCap.available(onPort:)#method#public static func available(onPort port: Int) -&gt; [ProtocolCap]</code>；<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue#closure#closure(cap)#callsite#ForEach(ProtocolCap.available(onPort: port), id: \.rawValue)</code>；框架动态调用：SwiftUI 按 ForEach 当前选项或端口生成内容。；位置见语法字段。
状态与副作用：读取设置并构造行；变更由独立 action 执行。
并发及生命周期：同步 SwiftUI 构建。
边界条件：源码范围无独立条件分支。
算法及性能：随枚举项/协议能力数增长；端口数固定四项，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)</code>。
语法位置：HStack(spacing: 5)；源码定位 L264–L282。
触发条件：SwiftUI 按 ForEach 当前选项或端口生成内容。
捕获值：读取当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-hstack-spacing-5-closure-foreach-protocolcap-available-onport-port-id-rawvalue-closure-sig1"></a>
### <code>SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue#closure#closure(cap)#callsite#ForEach(ProtocolCap.available(onPort: port), id: \.rawValue)
完整签名：<code>closure(cap)</code>；起止行：275–281；访问级别：private；所属类型/上下文：SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5。
功能与设计目的：按 ProtocolCap.available(onPort:) 生成该口的协议芯片。
输入参数：cap
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L275–L281 顺序：<code>ForEach(ProtocolCap.available(onPort: port), id: \.rawValue) { cap in；let on = s.protocolOn(cap, port: port)；chip(cap.label, on: on == true,；enabled: enabled &amp;&amp; on != nil) {；model.setProtocol(port: port, cap: cap, on: !(on ?? false))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue.closure@enabled-enabled-on-nil#closure#closure()#callsite#enabled: enabled &amp;&amp; on != nil)</code>；框架动态调用：SwiftUI 按 ForEach 当前选项或端口生成内容。；位置见语法字段。
状态与副作用：读取设置并构造行；变更由独立 action 执行。
并发及生命周期：同步 SwiftUI 构建。
边界条件：源码范围无独立条件分支。
算法及性能：随枚举项/协议能力数增长；端口数固定四项，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>。
语法位置：ForEach(ProtocolCap.available(onPort: port), id: \.rawValue)；源码定位 L275–L281。
触发条件：SwiftUI 按 ForEach 当前选项或端口生成内容。
捕获值：读取当前 item、port 或 cap。
输入输出与状态变化：输入 cap；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-hstack-spacing-5-closure-foreach-protocolcap-available-onport-port-id-rawvalue-closure-enabled-enabled-on-nil-closure-sig1"></a>
### <code>SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue.closure@enabled-enabled-on-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue.closure@enabled-enabled-on-nil#closure#closure()#callsite#enabled: enabled && on != nil)
完整签名：<code>closure()</code>；起止行：278–280；访问级别：private；所属类型/上下文：SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue。
功能与设计目的：点击协议芯片时取反当前状态并调用 model.setProtocol。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L278–L280 顺序：<code>enabled: enabled &amp;&amp; on != nil) {；model.setProtocol(port: port, cap: cap, on: !(on ?? false))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue#closure#closure(cap)#callsite#ForEach(ProtocolCap.available(onPort: port), id: \.rawValue)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5.closure@foreach-protocolcap-available-onport-port-id-rawvalue#closure#closure(cap)#callsite#ForEach(ProtocolCap.available(onPort: port), id: \.rawValue)</code>。
语法位置：enabled: enabled && on != nil)；源码定位 L278–L280。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-timersection-getter-sig1"></a>
### <code>SettingsView.timerSection</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection#getter#private var timerSection: some View { get }
完整签名：<code>private var timerSection: some View { get }</code>；起止行：287–303；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：显示四个端口当前分钟倒计时并提供设备端写入菜单。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L287–L303 顺序：<code>private var timerSection: some View {；section(&quot;充电器分钟倒计时&quot;, subtitle: &quot;蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。&quot;) {；ForEach(1...4, id: \.self) { port in；…；Spacer(minLength: 4)；countdownButton(port: port, current: s.countdowns[port - 1])</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol#closure#closure()#callsite#section(&quot;充电器分钟倒计时&quot;, subtitle: &quot;蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。&quot;) {</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定四口遍历，O(4)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-sig1"></a>
### <code>SettingsView.timerSection.closure@section-subtitle-cukcontrol</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol#closure#closure()#callsite#section("充电器分钟倒计时", subtitle: "蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。") {
完整签名：<code>closure()</code>；起止行：288–302；访问级别：private；所属类型/上下文：SettingsView.timerSection。
功能与设计目的：构建充电器执行的四口分钟倒计时控制区。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L288–L302 顺序：<code>section(&quot;充电器分钟倒计时&quot;, subtitle: &quot;蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。&quot;) {；ForEach(1...4, id: \.self) { port in；HStack(spacing: 6) {；…；Spacer(minLength: 4)；countdownButton(port: port, current: s.countdowns[port - 1])</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection#getter#private var timerSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.timerSection；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection#getter#private var timerSection: some View { get }</code>。
语法位置：section("充电器分钟倒计时", subtitle: "蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。") {；源码定位 L288–L302。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-foreach-1-4-id-self-closure-sig1"></a>
### <code>SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)
完整签名：<code>closure(port)</code>；起止行：289–301；访问级别：private；所属类型/上下文：SettingsView.timerSection.closure@section-subtitle-cukcontrol。
功能与设计目的：逐行展示四口倒计时和设置按钮。
输入参数：port
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L289–L301 顺序：<code>ForEach(1...4, id: \.self) { port in；HStack(spacing: 6) {；Text(PortData.portName(port))；…；Spacer(minLength: 4)；countdownButton(port: port, current: s.countdowns[port - 1])</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol#closure#closure()#callsite#section(&quot;充电器分钟倒计时&quot;, subtitle: &quot;蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。&quot;) {</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；框架动态调用：SwiftUI 按 ForEach 当前选项或端口生成内容。；位置见语法字段。
状态与副作用：读取设置并构造行；变更由独立 action 执行。
并发及生命周期：同步 SwiftUI 构建。
边界条件：源码范围无独立条件分支。
算法及性能：随枚举项/协议能力数增长；端口数固定四项，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.timerSection.closure@section-subtitle-cukcontrol；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol#closure#closure()#callsite#section(&quot;充电器分钟倒计时&quot;, subtitle: &quot;蓝牙写入后由充电器执行；断网、蓝牙断开或退出 CukControl 后仍有效。&quot;) {</code>。
语法位置：ForEach(1...4, id: \.self)；源码定位 L289–L301。
触发条件：SwiftUI 按 ForEach 当前选项或端口生成内容。
捕获值：读取当前 item、port 或 cap。
输入输出与状态变化：输入 port；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-foreach-1-4-id-self-closure-hstack-spacing-6-closure-sig1"></a>
### <code>SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)
完整签名：<code>closure()</code>；起止行：290–300；访问级别：private；所属类型/上下文：SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self。
功能与设计目的：排列当前端口名、倒计时文本和设置按钮。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L290–L300 顺序：<code>HStack(spacing: 6) {；Text(PortData.portName(port))；.font(Theme.medium.weight(.medium))；…；Spacer(minLength: 4)；countdownButton(port: port, current: s.countdowns[port - 1])</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6.closure@text-s-countdowns-port-1-map#closure#closure($0)#callsite#Text(s.countdowns[port - 1].map</code>；框架动态调用：SwiftUI 按 ForEach 当前选项或端口生成内容。；位置见语法字段。
状态与副作用：读取设置并构造行；变更由独立 action 执行。
并发及生命周期：同步 SwiftUI 构建。
边界条件：源码范围无独立条件分支。
算法及性能：随枚举项/协议能力数增长；端口数固定四项，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self#closure#closure(port)#callsite#ForEach(1...4, id: \.self)</code>。
语法位置：HStack(spacing: 6)；源码定位 L290–L300。
触发条件：SwiftUI 按 ForEach 当前选项或端口生成内容。
捕获值：读取当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-timersection-closure-section-subtitle-cukcontrol-closure-foreach-1-4-id-self-closure-hstack-spacing-6-closure-text-s-countdowns-port-1-map-closure-sig1"></a>
### <code>SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6.closure@text-s-countdowns-port-1-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6.closure@text-s-countdowns-port-1-map#closure#closure($0)#callsite#Text(s.countdowns[port - 1].map
完整签名：<code>closure($0)</code>；起止行：295–295；访问级别：private；所属类型/上下文：SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6。
功能与设计目的：把当前倒计时映射成“n 分钟后断开”或“未启用”。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L295–L295 顺序：<code>Text(s.countdowns[port - 1].map { $0 &gt; 0 ? &quot;\($0) 分钟后断开&quot; : &quot;未启用&quot; } ?? missingValue)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：timerSection 构造该端口行时调用。；位置见语法字段。
状态与副作用：只生成显示文本。
并发及生命周期：同步纯映射。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 可选值和数值判断。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection.closure@section-subtitle-cukcontrol.closure@foreach-1-4-id-self.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>。
语法位置：Text(s.countdowns[port - 1].map；源码定位 L295–L295。
触发条件：timerSection 构造该端口行时调用。
捕获值：读取 $0: Int? 当前倒计时。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-miscsection-getter-sig1"></a>
### <code>SettingsView.miscSection</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection#getter#private var miscSection: some View { get }
完整签名：<code>private var miscSection: some View { get }</code>；起止行：305–320；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：提供中文和 English 屏幕语言切换。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L305–L320 顺序：<code>private var miscSection: some View {；section(&quot;语言&quot;) {；HStack(spacing: 6) {；…；chip(&quot;English&quot;, on: s.language == 0, enabled: enabled &amp;&amp; s.language != nil) {；model.setLanguage(0)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:)#method#private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -&gt; Void) -&gt; some View</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section#closure#closure()#callsite#section(&quot;语言&quot;) {</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.section#method#private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View&lt;C: View&gt;(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -&gt; C) -&gt; some View</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：model.setLanguage(1)；model.setLanguage(0)
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：两个固定选项，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-miscsection-closure-section-closure-sig1"></a>
### <code>SettingsView.miscSection.closure@section</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section#closure#closure()#callsite#section("语言") {
完整签名：<code>closure()</code>；起止行：306–319；访问级别：private；所属类型/上下文：SettingsView.miscSection。
功能与设计目的：构建中文与 English 两项屏幕语言选择。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L306–L319 顺序：<code>section(&quot;语言&quot;) {；HStack(spacing: 6) {；Text(&quot;屏幕语言&quot;)；…；chip(&quot;English&quot;, on: s.language == 0, enabled: enabled &amp;&amp; s.language != nil) {；model.setLanguage(0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection#getter#private var miscSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.miscSection；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection#getter#private var miscSection: some View { get }</code>。
语法位置：section("语言") {；源码定位 L306–L319。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-miscsection-closure-section-closure-hstack-spacing-6-closure-sig1"></a>
### <code>SettingsView.miscSection.closure@section.closure@hstack-spacing-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)
完整签名：<code>closure()</code>；起止行：307–318；访问级别：private；所属类型/上下文：SettingsView.miscSection.closure@section。
功能与设计目的：排列屏幕语言标题与两个芯片。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L307–L318 顺序：<code>HStack(spacing: 6) {；Text(&quot;屏幕语言&quot;)；.font(Theme.medium)；…；chip(&quot;English&quot;, on: s.language == 0, enabled: enabled &amp;&amp; s.language != nil) {；model.setLanguage(0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section#closure#closure()#callsite#section(&quot;语言&quot;) {</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6.closure@chip-english-on-s-language-0-enabled-enabled-s-language-nil#closure#closure()#callsite#chip(&quot;English&quot;, on: s.language == 0, enabled: enabled &amp;&amp; s.language != nil)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6.closure@chip-on-s-language-1-enabled-enabled-s-language-nil#closure#closure()#callsite#chip(&quot;中文&quot;, on: s.language == 1, enabled: enabled &amp;&amp; s.language != nil) {</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.miscSection.closure@section；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section#closure#closure()#callsite#section(&quot;语言&quot;) {</code>。
语法位置：HStack(spacing: 6)；源码定位 L307–L318。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-miscsection-closure-section-closure-hstack-spacing-6-closure-chip-on-s-language-1-enabled-enabled-s-language-nil-closure-sig1"></a>
### <code>SettingsView.miscSection.closure@section.closure@hstack-spacing-6.closure@chip-on-s-language-1-enabled-enabled-s-language-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6.closure@chip-on-s-language-1-enabled-enabled-s-language-nil#closure#closure()#callsite#chip("中文", on: s.language == 1, enabled: enabled && s.language != nil) {
完整签名：<code>closure()</code>；起止行：312–314；访问级别：private；所属类型/上下文：SettingsView.miscSection.closure@section.closure@hstack-spacing-6。
功能与设计目的：点击中文芯片时调用 model.setLanguage(1)。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L312–L314 顺序：<code>chip(&quot;中文&quot;, on: s.language == 1, enabled: enabled &amp;&amp; s.language != nil) {；model.setLanguage(1)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.miscSection.closure@section.closure@hstack-spacing-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>。
语法位置：chip("中文", on: s.language == 1, enabled: enabled && s.language != nil) {；源码定位 L312–L314。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-miscsection-closure-section-closure-hstack-spacing-6-closure-chip-english-on-s-language-0-enabled-enabled-s-language-nil-closure-sig1"></a>
### <code>SettingsView.miscSection.closure@section.closure@hstack-spacing-6.closure@chip-english-on-s-language-0-enabled-enabled-s-language-nil</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6.closure@chip-english-on-s-language-0-enabled-enabled-s-language-nil#closure#closure()#callsite#chip("English", on: s.language == 0, enabled: enabled && s.language != nil)
完整签名：<code>closure()</code>；起止行：315–317；访问级别：private；所属类型/上下文：SettingsView.miscSection.closure@section.closure@hstack-spacing-6。
功能与设计目的：点击 English 芯片时调用 model.setLanguage(0)。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L315–L317 顺序：<code>chip(&quot;English&quot;, on: s.language == 0, enabled: enabled &amp;&amp; s.language != nil) {；model.setLanguage(0)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.miscSection.closure@section.closure@hstack-spacing-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection.closure@section.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>。
语法位置：chip("English", on: s.language == 0, enabled: enabled && s.language != nil)；源码定位 L315–L317。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-method-sig1"></a>
### <code>SettingsView.switchRow(_:hint:value:enabled:set:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:)#method#private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -> Void) -> some View
完整签名：<code>private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -&gt; Void) -&gt; some View</code>；起止行：324–343；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：把可选 Bool 渲染为标题、状态说明和 Toggle；nil 代表设备值未读到。
输入参数：_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -> Void
返回值与错误：Void) -> some View；不抛错。
实现流程：源码 L324–L343 顺序：<code>private func switchRow(_ title: String, hint: String,；value: Bool?, enabled: Bool,；set: @escaping (Bool) -&gt; Void) -&gt; some View {；…；.accessibilityLabel(title)；.disabled(!enabled)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection#getter#private var screenSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定一行布局，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-closure-hstack-spacing-6-closure-sig1"></a>
### <code>SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)
完整签名：<code>closure()</code>；起止行：327–342；访问级别：private；所属类型/上下文：SettingsView.switchRow(_:hint:value:enabled:set:)。
功能与设计目的：构建标题、说明和 Toggle 组成的通用开关行。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L327–L342 顺序：<code>HStack(spacing: 6) {；VStack(alignment: .leading, spacing: 1) {；Text(title)；…；.accessibilityLabel(title)；.disabled(!enabled)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:)#method#private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -&gt; Void) -&gt; some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@toggle-ison-binding-get#closure#closure()#callsite#Toggle(&quot;&quot;, isOn: Binding(get:</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@toggle-ison-binding-get-value-false-set#closure#closure($0)#callsite#Toggle(&quot;&quot;, isOn: Binding(get: { value ?? false }, set:</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@vstack-alignment-leading-spacing-1#closure#closure()#callsite#VStack(alignment: .leading, spacing: 1)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.switchRow(_:hint:value:enabled:set:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:)#method#private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -&gt; Void) -&gt; some View</code>。
语法位置：HStack(spacing: 6)；源码定位 L327–L342。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-closure-hstack-spacing-6-closure-vstack-alignment-leading-spacing-1-closure-sig1"></a>
### <code>SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@vstack-alignment-leading-spacing-1</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@vstack-alignment-leading-spacing-1#closure#closure()#callsite#VStack(alignment: .leading, spacing: 1)
完整签名：<code>closure()</code>；起止行：328–335；访问级别：private；所属类型/上下文：SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6。
功能与设计目的：显示标题及说明；值未知且已连接、非读取时显示“暂未读到此项”。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L328–L335 顺序：<code>VStack(alignment: .leading, spacing: 1) {；Text(title)；.font(Theme.medium)；…；.font(Theme.small)；.foregroundStyle(.secondary)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>。
语法位置：VStack(alignment: .leading, spacing: 1)；源码定位 L328–L335。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-closure-hstack-spacing-6-closure-toggle-ison-binding-get-closure-sig1"></a>
### <code>SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@toggle-ison-binding-get</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@toggle-ison-binding-get#closure#closure()#callsite#Toggle("", isOn: Binding(get:
完整签名：<code>closure()</code>；起止行：337–337；访问级别：private；所属类型/上下文：SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6。
功能与设计目的：Toggle读取 value ?? false。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：getter返回 value ?? false；setter将新 Bool 传给 set。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 读取或写入对应 Binding 时调用。；位置见语法字段。
状态与副作用：读取模式/开关值，或将新值交给设置回调。
并发及生命周期：同步 Binding 回调。
边界条件：源码范围无独立条件分支。
算法及性能：一次读取或回调，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>。
语法位置：Toggle("", isOn: Binding(get:；源码定位 L337–L337。
触发条件：SwiftUI 读取或写入对应 Binding 时调用。
捕获值：读取 panel 或父函数提供的 value/set。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-closure-hstack-spacing-6-closure-toggle-ison-binding-get-value-false-set-closure-sig1"></a>
### <code>SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@toggle-ison-binding-get-value-false-set</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6.closure@toggle-ison-binding-get-value-false-set#closure#closure($0)#callsite#Toggle("", isOn: Binding(get: { value ?? false }, set:
完整签名：<code>closure($0)</code>；起止行：337–337；访问级别：private；所属类型/上下文：SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6。
功能与设计目的：Toggle变化时把新 Bool 交给 set 回调。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：getter返回 value ?? false；setter将新 Bool 传给 set。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 读取或写入对应 Binding 时调用。；位置见语法字段。
状态与副作用：读取模式/开关值，或将新值交给设置回调。
并发及生命周期：同步 Binding 回调。
边界条件：源码范围无独立条件分支。
算法及性能：一次读取或回调，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>。
语法位置：Toggle("", isOn: Binding(get: { value ?? false }, set:；源码定位 L337–L337。
触发条件：SwiftUI 读取或写入对应 Binding 时调用。
捕获值：读取 panel 或父函数提供的 value/set。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-chip-on-enabled-action-method-sig1"></a>
### <code>SettingsView.chip(_:on:enabled:action:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:)#method#private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -> Void) -> some View
完整签名：<code>private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -&gt; Void) -&gt; some View</code>；起止行：345–367；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：构建可复用的选择芯片外观，并把 action 交给 Button。
输入参数：_ title: String, on: Bool, enabled: Bool, action: @escaping () -> Void
返回值与错误：Void) -> some View；不抛错。
实现流程：源码 L345–L367 顺序：<code>private func chip(_ title: String, on: Bool, enabled: Bool,；action: @escaping () -&gt; Void) -&gt; some View {；Button(action: action) {；…；.buttonStyle(.plain)；.disabled(!enabled)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.miscSection#getter#private var miscSection: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.powerSection#getter#private var powerSection: some View { get }</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.screenSection#getter#private var screenSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:).closure@button-action-action#closure#closure()#callsite#Button(action: action)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定控件构造，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-chip-on-enabled-action-closure-button-action-action-closure-sig1"></a>
### <code>SettingsView.chip(_:on:enabled:action:).closure@button-action-action</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:).closure@button-action-action#closure#closure()#callsite#Button(action: action)
完整签名：<code>closure()</code>；起止行：347–364；访问级别：private；所属类型/上下文：SettingsView.chip(_:on:enabled:action:)。
功能与设计目的：构建 chip 文字和选中外观，并将 action 参数交给 Button。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：源码 L347–L364 顺序：<code>Button(action: action) {；Text(title)；.font(Theme.small.weight(on ? .semibold : .regular))；…；)；.contentShape(Rectangle())</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:)#method#private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -&gt; Void) -&gt; some View</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.chip(_:on:enabled:action:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.chip(_:on:enabled:action:)#method#private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -&gt; Void) -&gt; some View</code>。
语法位置：Button(action: action)；源码定位 L347–L364。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-countdownbutton-port-current-method-sig1"></a>
### <code>SettingsView.countdownButton(port:current:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -> some View
完整签名：<code>private func countdownButton(port: Int, current: Int?) -&gt; some View</code>；起止行：369–393；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：显示端口当前倒计时；点击后调用 popUpCountdown 展开菜单。
输入参数：port: Int, current: Int?
返回值与错误：some View；不抛错。
实现流程：源码 L369–L393 顺序：<code>private func countdownButton(port: Int, current: Int?) -&gt; some View {；Button {；popUpCountdown(port: port, current: current)；…；.help(&quot;设定后到点自动断开这一口（0 = 关闭）；未读到现值时仍可尝试写入&quot;)；.accessibilityLabel(&quot;\(PortData.portName(port)) 定时断电，\(current.map(CountdownOption.label) ?? &quot;暂无数据&quot;)&quot;)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.timerSection#getter#private var timerSection: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@button#closure#closure()#callsite#Button</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@label#closure#closure()#callsite#} label:</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：.help(&quot;设定后到点自动断开这一口（0 = 关闭）；未读到现值时仍可尝试写入&quot;)
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定按钮内容构造，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-countdownbutton-port-current-closure-button-closure-sig1"></a>
### <code>SettingsView.countdownButton(port:current:).closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@button#closure#closure()#callsite#Button
完整签名：<code>closure()</code>；起止行：370–372；访问级别：private；所属类型/上下文：SettingsView.countdownButton(port:current:)。
功能与设计目的：激活倒计时按钮时弹出对应端口的 NSMenu。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：源码 L370–L372 顺序：<code>Button {；popUpCountdown(port: port, current: current)；} label: {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -&gt; some View</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：用户激活对应设置芯片/按钮时调用。；位置见语法字段。
状态与副作用：发送相应设置动作，或弹出倒计时菜单。
并发及生命周期：同步 UI action；设备操作由 SettingsController 异步执行。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 事件分派；设备操作未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.countdownButton(port:current:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -&gt; some View</code>。
语法位置：Button；源码定位 L370–L372。
触发条件：用户激活对应设置芯片/按钮时调用。
捕获值：读取 model 及当前 item、port 或 cap。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-countdownbutton-port-current-closure-label-closure-sig1"></a>
### <code>SettingsView.countdownButton(port:current:).closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@label#closure#closure()#callsite#} label:
完整签名：<code>closure()</code>；起止行：372–388；访问级别：private；所属类型/上下文：SettingsView.countdownButton(port:current:)。
功能与设计目的：显示当前倒计时标签、下拉图标与状态样式。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L372–L388 顺序：<code>} label: {；HStack(spacing: 3) {；Text(current.map(CountdownOption.label) ?? &quot;—&quot;)；…；)；.contentShape(Rectangle())</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -&gt; some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@label.closure@hstack-spacing-3#closure#closure()#callsite#HStack(spacing: 3)</code>；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.countdownButton(port:current:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -&gt; some View</code>。
语法位置：} label:；源码定位 L372–L388。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-countdownbutton-port-current-closure-label-closure-hstack-spacing-3-closure-sig1"></a>
### <code>SettingsView.countdownButton(port:current:).closure@label.closure@hstack-spacing-3</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@label.closure@hstack-spacing-3#closure#closure()#callsite#HStack(spacing: 3)
完整签名：<code>closure()</code>；起止行：373–378；访问级别：private；所属类型/上下文：SettingsView.countdownButton(port:current:).closure@label。
功能与设计目的：排列倒计时文字和下拉箭头。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L373–L378 顺序：<code>HStack(spacing: 3) {；Text(current.map(CountdownOption.label) ?? &quot;—&quot;)；.font(Theme.small.weight((current ?? 0) &gt; 0 ? .semibold : .regular))；Image(systemName: &quot;chevron.down&quot;)；.font(Theme.small.weight(.semibold))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@label#closure#closure()#callsite#} label:</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.countdownButton(port:current:).closure@label；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:).closure@label#closure#closure()#callsite#} label:</code>。
语法位置：HStack(spacing: 3)；源码定位 L373–L378。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-popupcountdown-port-current-method-sig1"></a>
### <code>SettingsView.popUpCountdown(port:current:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)
完整签名：<code>private func popUpCountdown(port: Int, current: Int?)</code>；起止行：397–413；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：创建关闭自动启用的 NSMenu，为每个 CountdownOption 设置 target、分钟值及当前选中态，再显示于鼠标位置。
输入参数：port: Int, current: Int?
返回值与错误：Void；不抛错。
实现流程：源码 L397–L413 顺序：<code>private func popUpCountdown(port: Int, current: Int?) {；let menu = NSMenu()；menu.autoenablesItems = false；…；let p = NSEvent.mouseLocation；menu.popUp(positioning: nil, at: NSPoint(x: p.x - 6, y: p.y - 6), in: nil)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.countdownButton(port:current:)#method#private func countdownButton(port: Int, current: Int?) -&gt; some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#CountdownOption.label(_:)#method#public static func label(_ minutes: Int) -&gt; String</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#PickIntTarget.pick(_:)#method#@objc func pick(_ sender: NSMenuItem)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:).closure@let-target-pickinttarget#closure#closure(v)#callsite#let target = PickIntTarget</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:).closure@mi-state-current-map#closure#closure($0)#callsite#mi.state = current.map</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let menu = NSMenu()；menu.autoenablesItems = false；let target = PickIntTarget { [model] v in model.setCountdown(port: port, minutes: v) }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：for v in CountdownOption.all {
算法及性能：菜单项数为 CountdownOption.all 数量；构造耗时和对象空间均为 O(n)，选项枚举为固定大小。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-popupcountdown-port-current-closure-let-target-pickinttarget-closure-sig1"></a>
### <code>SettingsView.popUpCountdown(port:current:).closure@let-target-pickinttarget</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:).closure@let-target-pickinttarget#closure#closure(v)#callsite#let target = PickIntTarget
完整签名：<code>closure(v)</code>；起止行：401–401；访问级别：private；所属类型/上下文：SettingsView.popUpCountdown(port:current:)。
功能与设计目的：创建 PickIntTarget 回调，使菜单选择的分钟数写回当前端口。
输入参数：v
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：NSMenuItem 选中后通过 representedObject 取 Int，交给捕获的 handler，再更新 model 对应端口倒计时。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：NSMenuItem 选择后 AppKit 调用 PickIntTarget.pick。；位置见语法字段。
状态与副作用：将 representedObject 的 Int 分钟值交给 model.setCountdown。
并发及生命周期：同步菜单回调。
边界条件：源码范围无独立条件分支。
算法及性能：类型转换和回调均为 O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.popUpCountdown(port:current:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)</code>。
语法位置：let target = PickIntTarget；源码定位 L401–L401。
触发条件：NSMenuItem 选择后 AppKit 调用 PickIntTarget.pick。
捕获值：捕获 model 与当前 port。
输入输出与状态变化：输入 v；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-popupcountdown-port-current-closure-mi-state-current-map-closure-sig1"></a>
### <code>SettingsView.popUpCountdown(port:current:).closure@mi-state-current-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:).closure@mi-state-current-map#closure#closure($0)#callsite#mi.state = current.map
完整签名：<code>closure($0)</code>；起止行：408–408；访问级别：private；所属类型/上下文：SettingsView.popUpCountdown(port:current:)。
功能与设计目的：比较菜单项分钟数与 current，决定选中态。
输入参数：$0
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：比较 $0 与 current；相等返回 true 供菜单 state 设为 .on。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：NSMenu 构造 CountdownOption 菜单项时调用。；位置见语法字段。
状态与副作用：返回菜单项选中状态。
并发及生命周期：同步值比较。
边界条件：源码范围无独立条件分支。
算法及性能：O(1) 比较；总菜单项数随选项数线性增长。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.popUpCountdown(port:current:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)</code>。
语法位置：mi.state = current.map；源码定位 L408–L408。
触发条件：NSMenu 构造 CountdownOption 菜单项时调用。
捕获值：读取 current 和当前 $0。
输入输出与状态变化：输入 $0；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingsview-missingvalue-getter-sig1"></a>
### <code>SettingsView.missingValue</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.missingValue#getter#private var missingValue: String { get }
完整签名：<code>private var missingValue: String { get }</code>；起止行：415–418；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：未连接返回“—”；连接后按 loading 返回“读取中…”或“暂未读到”。
输入参数：无显式参数；读取实例状态。
返回值与错误：String；不抛错。
实现流程：源码 L415–L418 顺序：<code>private var missingValue: String {；if !model.connected { return &quot;—&quot; }；return model.loading ? &quot;读取中…&quot; : &quot;暂未读到&quot;</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if !model.connected { return &quot;—&quot; }
算法及性能：O(1) 状态分支。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-statusline-getter-sig1"></a>
### <code>SettingsView.statusLine</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.statusLine#getter#private var statusLine: some View { get }
完整签名：<code>private var statusLine: some View { get }</code>；起止行：421–447；访问级别：private；所属类型/上下文：SettingsView。
功能与设计目的：依据错误、连接、忙碌/读取、设置缺失或已读数量显示对应提示。
输入参数：无显式参数；读取实例状态。
返回值与错误：some View；不抛错。
实现流程：源码 L421–L447 顺序：<code>private var statusLine: some View {；if let err = model.error {；Text(err)；…；.font(Theme.small)；.foregroundColor(Theme.dim)</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.statusLine.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if let err = model.error {
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let err = model.error {
算法及性能：O(1) 状态分支与固定视图构造。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingsview-statusline-closure-hstack-spacing-5-closure-sig1"></a>
### <code>SettingsView.statusLine.closure@hstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.statusLine.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)
完整签名：<code>closure()</code>；起止行：433–437；访问级别：private；所属类型/上下文：SettingsView.statusLine。
功能与设计目的：按错误、连接、忙碌、未读或已读状态显示提示。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：SwiftUI ViewBuilder 内容。
实现流程：源码 L433–L437 顺序：<code>HStack(spacing: 5) {；ProgressView().controlSize(.mini)；Text(model.busy ? &quot;正在写入设备并回读…&quot; : &quot;正在读取设备设置…&quot;)；.font(Theme.small).foregroundColor(Theme.dim)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.statusLine#getter#private var statusLine: some View { get }</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SwiftUI 构建 SettingsView 对应属性时调用。；位置见语法字段。
状态与副作用：读取状态并组合子视图，不直接写设备。
并发及生命周期：同步 ViewBuilder；未标记 async。
边界条件：源码范围无独立条件分支。
算法及性能：固定子视图构造；循环规模由枚举或四口列表决定，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsView.statusLine；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.statusLine#getter#private var statusLine: some View { get }</code>。
语法位置：HStack(spacing: 5)；源码定位 L433–L437。
触发条件：SwiftUI 构建 SettingsView 对应属性时调用。
捕获值：读取父视图的 model、panel、s、enabled 或局部参数。
输入输出与状态变化：输入 closure()；返回 SwiftUI ViewBuilder 内容。；状态变化见副作用字段。

<a id="sym-settingswindow-pickinttarget-init-initializer-sig1"></a>
### <code>PickIntTarget.init(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#PickIntTarget.init(_:)#initializer#init(_ handler: @escaping (Int) -> Void)
完整签名：<code>init(_ handler: @escaping (Int) -&gt; Void)</code>；起止行：453–453；访问级别：internal；所属类型/上下文：PickIntTarget。
功能与设计目的：保存 NSMenuItem 选择整数后执行的 handler。
输入参数：_ handler: @escaping (Int) -> Void
返回值与错误：初始化所属类型；不抛错。
实现流程：源码 L453–L453 顺序：<code>init(_ handler: @escaping (Int) -&gt; Void) { self.handler = handler }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：init(_ handler: @escaping (Int) -&gt; Void) { self.handler = handler }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：保存一个闭包引用，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-pickinttarget-pick-method-sig1"></a>
### <code>PickIntTarget.pick(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#PickIntTarget.pick(_:)#method#@objc func pick(_ sender: NSMenuItem)
完整签名：<code>@objc func pick(_ sender: NSMenuItem)</code>；起止行：454–456；访问级别：internal；所属类型/上下文：PickIntTarget。
功能与设计目的：将 representedObject 转为 Int；转换成功才调用 handler。
输入参数：_ sender: NSMenuItem
返回值与错误：Void；不抛错。
实现流程：源码 L454–L456 顺序：<code>@objc func pick(_ sender: NSMenuItem) {；if let v = sender.representedObject as? Int { handler(v) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsView.popUpCountdown(port:current:)#method#private func popUpCountdown(port: Int, current: Int?)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：if let v = sender.representedObject as? Int { handler(v) }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if let v = sender.representedObject as? Int { handler(v) }
算法及性能：一次类型转换与回调，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-init-initializer-sig1"></a>
### <code>SettingsController.init()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.init()#initializer#override init()
完整签名：<code>override init()</code>；起止行：472–475；访问级别：internal；所属类型/上下文：SettingsController。
功能与设计目的：建立设置控制器，并将模型 onAction 指向控制器 perform。
输入参数：无显式参数；读取实例状态。
返回值与错误：初始化所属类型；不抛错。
实现流程：源码 L472–L475 顺序：<code>override init() {；super.init()；model.onAction = { [weak self] action in self?.perform(action) }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.init().closure@model-onaction#closure#closure(action)#callsite#model.onAction =</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：model.onAction = { [weak self] action in self?.perform(action) }
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定字段初始化与闭包绑定，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-init-closure-model-onaction-closure-sig1"></a>
### <code>SettingsController.init().closure@model-onaction</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.init().closure@model-onaction#closure#closure(action)#callsite#model.onAction =
完整签名：<code>closure(action)</code>；起止行：474–474；访问级别：internal；所属类型/上下文：SettingsController.init()。
功能与设计目的：将 SettingsModel.onAction 转发给 perform，并弱捕获控制器。
输入参数：action
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L474–L474 顺序：<code>model.onAction = { [weak self] action in self?.perform(action) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.init()#initializer#override init()</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SettingsModel 发出 onAction 时同步调用。；位置见语法字段。
状态与副作用：控制器仍存在时把 action 交给 perform。
并发及生命周期：同步模型回调；perform 按动作启动 MainActor Task。
边界条件：源码范围无独立条件分支。
算法及性能：一次弱引用读取和动作派发，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsController.init()；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.init()#initializer#override init()</code>。
语法位置：model.onAction =；源码定位 L474–L474。
触发条件：SettingsModel 发出 onAction 时同步调用。
捕获值：[weak self] 捕获 SettingsController。
输入输出与状态变化：输入 action；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingscontroller-updateconnection-method-sig1"></a>
### <code>SettingsController.updateConnection(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.updateConnection(_:)#method#func updateConnection(_ device: TrayDevice)
完整签名：<code>func updateConnection(_ device: TrayDevice)</code>；起止行：477–482；访问级别：internal；所属类型/上下文：SettingsController。
功能与设计目的：忽略非当前设备；更新当前会话，且仅在连接刚恢复、窗口可见时重读。
输入参数：_ device: TrayDevice
返回值与错误：Void；不抛错。
实现流程：源码 L477–L482 顺序：<code>func updateConnection(_ device: TrayDevice) {；guard model.deviceAddress == device.profile.id else { return }；let wasConnected = model.connected；attach(device)；if !wasConnected, model.connected, window?.isVisible == true { model.reload() }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.attach(_:)#method#private func attach(_ device: TrayDevice?)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let wasConnected = model.connected
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard model.deviceAddress == device.profile.id else { return }；if !wasConnected, model.connected, window?.isVisible == true { model.reload() }
算法及性能：固定 ID/状态比较与更新，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-detachdevice-method-sig1"></a>
### <code>SettingsController.detachDevice(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.detachDevice(_:)#method#func detachDevice(_ id: String)
完整签名：<code>func detachDevice(_ id: String)</code>；起止行：484–486；访问级别：internal；所属类型/上下文：SettingsController。
功能与设计目的：设备 ID 与当前设置目标一致时清除当前会话关联。
输入参数：_ id: String
返回值与错误：Void；不抛错。
实现流程：源码 L484–L486 顺序：<code>func detachDevice(_ id: String) {；if model.deviceAddress == id { attach(nil) }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.attach(_:)#method#private func attach(_ device: TrayDevice?)</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：无直接写入；读取或视图构造。
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if model.deviceAddress == id { attach(nil) }
算法及性能：一次 ID 比较及可选 attach，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-attach-method-sig1"></a>
### <code>SettingsController.attach(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.attach(_:)#method#private func attach(_ device: TrayDevice?)
完整签名：<code>private func attach(_ device: TrayDevice?)</code>；起止行：488–504；访问级别：private；所属类型/上下文：SettingsController。
功能与设计目的：绑定设备/会话；身份变化或断连时递增 bindingID 并清空旧设备设置状态。
输入参数：_ device: TrayDevice?
返回值与错误：Void；不抛错。
实现流程：提取 id/session/label/connected；设备身份变更或在线转离线时递增 bindingID、替换会话并重置设置/错误/loading/busy；最后更新 label/connected。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.detachDevice(_:)#method#func detachDevice(_ id: String)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.show(panelModel:device:schedule:)#method#func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.updateConnection(_:)#method#func updateConnection(_ device: TrayDevice)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let id = device?.profile.id；let nextSession = device?.session；let label = device?.profile.label ?? &quot;未选择设备&quot;
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if model.deviceAddress != id || session !== nextSession || (model.connected &amp;&amp; !connected) {；if model.deviceLabel != label { model.deviceLabel = label }；if model.connected != connected { model.connected = connected }
算法及性能：固定身份比较和小型设置状态重置，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-show-panelmodel-device-schedule-method-sig1"></a>
### <code>SettingsController.show(panelModel:device:schedule:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.show(panelModel:device:schedule:)#method#func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule)
完整签名：<code>func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule)</code>；起止行：506–518；访问级别：internal；所属类型/上下文：SettingsController。
功能与设计目的：更新设备绑定，创建或复用窗口、显示并适配屏幕，记录窗口尺寸；已连接时发起读取。
输入参数：panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule
返回值与错误：Void；不抛错。
实现流程：源码 L506–L518 顺序：<code>func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule) {；attach(device)；let firstTime = window == nil；…；+ &quot;内容 \(Int(hosting?.fittingSize.width ?? 0))x\(Int(hosting?.fittingSize.height ?? 0))&quot;)；if model.connected { model.reload() }</code>。
调用关系：直接调用者 Symbol_ID：未知：当前索引未记录直接关系。；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.attach(_:)#method#private func attach(_ device: TrayDevice?)</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.fitWindow()#method#private func fitWindow()</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.makeWindow(panelModel:schedule:)#method#private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -&gt; NSWindow</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let firstTime = window == nil；let win = window ?? makeWindow(panelModel: panelModel, schedule: schedule)；window = win
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：if firstTime { win.center() }；if model.connected { model.reload() }
算法及性能：固定 AppKit 调用和状态读取；设备回读异步执行，未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-makewindow-panelmodel-schedule-method-sig1"></a>
### <code>SettingsController.makeWindow(panelModel:schedule:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.makeWindow(panelModel:schedule:)#method#private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -> NSWindow
完整签名：<code>private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -&gt; NSWindow</code>；起止行：520–543；访问级别：private；所属类型/上下文：SettingsController。
功能与设计目的：创建 FirstMouseHostingView 与 480 宽 NSWindow，设置尺寸限制、透明标题栏、浮动层级、委托和根视图。
输入参数：panelModel: PanelModel, schedule: ClockSchedule
返回值与错误：NSWindow；不抛错。
实现流程：创建关闭 action 接 performClose 的 FirstMouseHostingView；配置 480×660 可调窗口、尺寸限制、浮动层级及 delegate，再装入 host。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.show(panelModel:device:schedule:)#method#func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.makeWindow(panelModel:schedule:).closure@onclose#closure#closure()#callsite#onClose:</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：let host = FirstMouseHostingView(rootView: SettingsView(model: model, panel: panelModel, schedule: schedule,；self?.window?.performClose(nil)；hosting = host
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：源码范围无独立条件分支。
算法及性能：固定数量 AppKit/SwiftUI 对象构造，O(1)；呈现成本未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-makewindow-panelmodel-schedule-closure-onclose-closure-sig1"></a>
### <code>SettingsController.makeWindow(panelModel:schedule:).closure@onclose</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.makeWindow(panelModel:schedule:).closure@onclose#closure#closure()#callsite#onClose:
完整签名：<code>closure()</code>；起止行：522–524；访问级别：private；所属类型/上下文：SettingsController.makeWindow(panelModel:schedule:)。
功能与设计目的：关闭回调请求 NSWindow.performClose(nil)。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：由调用点上下文推断；源码未标记 throws。
实现流程：源码 L522–L524 顺序：<code>onClose: { [weak self] in；self?.window?.performClose(nil)；}))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.makeWindow(panelModel:schedule:)#method#private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -&gt; NSWindow</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SettingsView 关闭回调触发。；位置见语法字段。
状态与副作用：调用 window.performClose(nil)。
并发及生命周期：同步 AppKit 回调；弱捕获避免强引用环。
边界条件：源码范围无独立条件分支。
算法及性能：一次可选引用读取和窗口调用，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsController.makeWindow(panelModel:schedule:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.makeWindow(panelModel:schedule:)#method#private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -&gt; NSWindow</code>。
语法位置：onClose:；源码定位 L522–L524。
触发条件：SettingsView 关闭回调触发。
捕获值：[weak self] 捕获 SettingsController。
输入输出与状态变化：输入 closure()；返回 由调用点上下文推断；源码未标记 throws。；状态变化见副作用字段。

<a id="sym-settingswindow-settingscontroller-fitwindow-method-sig1"></a>
### <code>SettingsController.fitWindow()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.fitWindow()#method#private func fitWindow()
完整签名：<code>private func fitWindow()</code>；起止行：546–556；访问级别：private；所属类型/上下文：SettingsController。
功能与设计目的：将窗口宽度保持 480，并将高度和原点限制在屏幕可见区域。
输入参数：无显式参数；读取实例状态。
返回值与错误：Void；不抛错。
实现流程：取屏幕 visibleFrame 内缩 8；宽设 480，高限制到可见高度；钳制 x/y，更新 maxSize 并应用 frame。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.show(panelModel:device:schedule:)#method#func show(panelModel: PanelModel, device: TrayDevice?, schedule: ClockSchedule)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：guard let win = window, let screen = win.screen ?? NSScreen.main else { return }；let visible = screen.visibleFrame.insetBy(dx: 8, dy: 8)；var frame = win.frame
并发及生命周期：同步执行；源码未标注 actor 隔离或并发任务。
边界条件：guard let win = window, let screen = win.screen ?? NSScreen.main else { return }
算法及性能：固定矩形运算和窗口更新，O(1)。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-perform-method-sig1"></a>
### <code>SettingsController.perform(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)
完整签名：<code>private func perform(_ action: SettingsAction)</code>；起止行：560–613；访问级别：private；所属类型/上下文：SettingsController。
功能与设计目的：无 session 时清状态并显示未连接错误；reload 单独回读；其他动作调用对应 DeviceSession setter，记录结果后按 bindingID 回读。
输入参数：_ action: SettingsAction
返回值与错误：Void；不抛错。
实现流程：无 session 时重置 busy/loading 并报错；reload 分支异步回读；其它 action 按 case 调 DeviceSession setter；记录写入结果；bindingID 匹配后再次回读设置并清 busy。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.init()#initializer#override init()</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:).closure@task#closure#closure()#callsite#Task</code>；<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:).closure@task#closure#closure()#callsite#Task#occurrence#2</code>；框架动态调用：源码未确认额外框架动态入口。
状态与副作用：源码可见写入/调用：model.loading = false；model.busy = false；model.error = &quot;还没连上充电器&quot;
并发及生命周期：含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。
边界条件：guard let session else {；if case .reload = action {；guard self.bindingID == binding else { return }
算法及性能：每个设置动作一次设备写入及一次回读；BLE 等待未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。

<a id="sym-settingswindow-settingscontroller-perform-closure-task-closure-sig1"></a>
### <code>SettingsController.perform(_:).closure@task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:).closure@task#closure#closure()#callsite#Task
完整签名：<code>closure()</code>；起止行：569–574；访问级别：private；所属类型/上下文：SettingsController.perform(_:)。
功能与设计目的：reload 任务异步回读设置，并丢弃过期设备绑定结果。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：await session.reloadSettings()；bindingID未变时更新 model.settings 并清 loading。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SettingsController.perform 创建的 MainActor Task 执行。；位置见语法字段。
状态与副作用：执行设置回读/写入，更新 model 状态并写日志。
并发及生命周期：Task 显式运行于 MainActor；每个 await 后核对 bindingID，过滤旧设备结果。
边界条件：guard self.bindingID == binding else { return }
算法及性能：每个非 reload 动作执行一次写入和一次回读；BLE 等待未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsController.perform(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)</code>。
语法位置：Task；源码定位 L569–L574。
触发条件：SettingsController.perform 创建的 MainActor Task 执行。
捕获值：捕获 session、binding ID、action 与控制器 self。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。

<a id="sym-settingswindow-settingscontroller-perform-closure-task-closure-sig2"></a>
### <code>SettingsController.perform(_:).closure@task</code>
Symbol_ID: src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:).closure@task#closure#closure()#callsite#Task#occurrence#2
完整签名：<code>closure()</code>；起止行：580–612；访问级别：private；所属类型/上下文：SettingsController.perform(_:)。
功能与设计目的：设备写入任务调用 DeviceSession，记录结果并回读最终状态。
输入参数：无显式参数；输入来自调用上下文。
返回值与错误：Void；闭包不抛错。
实现流程：按 SettingsAction 分派 setter；记录结果；设备绑定未变时回读并再次核对 bindingID，再写入 settings、清 busy。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)</code>；直接被调者 Symbol_ID：未知：当前索引未记录直接关系。；框架动态调用：SettingsController.perform 创建的 MainActor Task 执行。；位置见语法字段。
状态与副作用：执行设置回读/写入，更新 model 状态并写日志。
并发及生命周期：Task 显式运行于 MainActor；每个 await 后核对 bindingID，过滤旧设备结果。
边界条件：switch action {；case .reload:；case .screenTimeout(let v):
算法及性能：每个非 reload 动作执行一次写入和一次回读；BLE 等待未量测。
需求及验证证据：需求编号未由索引关联；未找到本实现体直接测试；本轮未执行测试或构建。
父实现体：SettingsController.perform(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#SettingsController.perform(_:)#method#private func perform(_ action: SettingsAction)</code>。
语法位置：Task#occurrence#2；源码定位 L580–L612。
触发条件：SettingsController.perform 创建的 MainActor Task 执行。
捕获值：捕获 session、binding ID、action 与控制器 self。
输入输出与状态变化：输入 closure()；返回 Void；闭包不抛错。；状态变化见副作用字段。
