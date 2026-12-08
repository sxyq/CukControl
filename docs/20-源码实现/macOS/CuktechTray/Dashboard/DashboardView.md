# DashboardView.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。独立窗口 root 由 CukControlApp 的 Window(id: monitor) 创建；本文件管理窗口内导航、报告列表及工具栏。

## 普通实现体

<a id="sym-dashboardview-dashboardview-archiveentries-getter-sig1"></a>
### <code>DashboardView.archiveEntries</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.archiveEntries#getter#private var archiveEntries: [CaptureArchiveEntry] { get }
完整签名：private var archiveEntries: [CaptureArchiveEntry] { get }；起止行：19–21；访问级别：private；所属类型：DashboardView。
功能与设计目的：从本地 archiveCaptures 与 archiveOrder 生成分组行。
输入参数：无。
返回值与错误：[CaptureArchiveEntry]。
实现流程：调用 CaptureResult.orderedArchiveGroups；逐组构造 CaptureArchiveEntry。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:)#method#public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.archiveEntries.closure@captureresult-orderedarchivegroups-archivecaptures-by-archiveorder-map#closure#closure($0)#callsite#CaptureResult.orderedArchiveGroups(archiveCaptures, by: archiveOrder).map</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：只构造新数组。
并发及生命周期：SwiftUI 求值时同步读取视图状态。
边界条件：输入空时返回空组。
算法及性能：O(n log n) 或由 orderedArchiveGroups 实现决定；另构造 O(n) 归档条目。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)
完整签名：closure()；起止行：140–214；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:)。
功能与设计目的：在 SwiftUI 结果构建器中生成父视图的子视图或布局内容。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0 执行；源码位置 L140–L214：<code>VStack(alignment: .leading, spacing: 0) { ⟶ HStack(spacing: 11) { ⟶ … ⟶ DashboardSidebarStatus(model: model).padding(.horizontal, 15).padding(.bottom, 14) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:)#method#private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self#closure#closure(ids)#callsite#.contextMenu(forSelectionType: String.self)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11#closure#closure()#callsite#HStack(spacing: 11)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation#closure#closure()#callsite#List(selection: $selection.animation(archiveAnimation))</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction#closure#closure(ids)#callsite#} primaryAction:</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：if activeCapturePort != nil {；if records.isEmpty {
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DashboardView.dashboardSidebar(records:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:)#method#private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View。
语法位置：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0；源码定位 L140–L214。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；属于源码调用语义，未作为运行结果验证。
捕获值：records。
输入、输出与状态变化：输入 无显式参数；返回语义：SwiftUI/Charts 结果构建器类型由调用点上下文推断；源码未显式标注闭包返回类型；状态变化：仅生成 SwiftUI/Charts 子视图；子控件 action 的状态更改由各自条目说明。。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-header-closure-hstack-closure-hasselecteddevice-archivedevice-isempty-sortedbydate-archiveorder-isempty-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack.closure@hasselecteddevice-archivedevice-isempty-sortedbydate-archiveorder-isempty</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack.closure@hasselecteddevice-archivedevice-isempty-sortedbydate-archiveorder-isempty#closure#closure()#callsite#hasSelectedDevice: !archiveDevice.isEmpty, sortedByDate: archiveOrder.isEmpty)
完整签名：closure()；起止行：194–196；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack。
功能与设计目的：执行父实现体调用点要求的闭包逻辑；源码片段列出调用语句。
输入参数：索引参数：无显式参数；外层引用见“捕获值”。
返回值与错误：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；闭包签名未标记 throws；源码内错误处理见闭包语句，其他错误传播语义由调用 API 决定。
实现流程：按调用点 DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack.closure@hasselecteddevice-archivedevice-isempty-sortedbydate-archiveorder-isempty 执行；源码位置 L194–L196：<code>hasSelectedDevice: !archiveDevice.isEmpty, sortedByDate: archiveOrder.isEmpty) { ⟶ model.setCaptureReportOrder([]) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack#closure#closure()#callsite#HStack</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：闭包动态调用者未从当前源码调用点确认。
状态与副作用：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.setCaptureReportOrder。
并发及生命周期：由 SwiftUI/Charts 求值父视图时同步构建；生命周期随视图/图表实例，源码未声明独立 actor。
边界条件：闭包体无独立 guard/if；适用集合、事件和视图状态由调用点决定。
算法及性能：单次执行按源码为 O(1) 或固定视图结构；SwiftUI/Charts 分配与绘制资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack#closure#closure()#callsite#HStack。
语法位置：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack.closure@hasselecteddevice-archivedevice-isempty-sortedbydate-archiveorder-isempty；源码定位 L194–L196。
触发条件：闭包动态调用者未从当前源码调用点确认；属于源码调用语义，未作为运行结果验证。
捕获值：未发现可确认的外层值引用；源码未列显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回语义：由 Swift 调用点闭包上下文推断；源码未显式标注返回类型；状态变化：闭包内状态写入：无独立 ViewState 赋值；模型/回调成员调用：model.setCaptureReportOrder。。

<a id="sym-dashboardview-dashboardview-filteredarchiverecords-method-sig1"></a>
### <code>DashboardView.filteredArchiveRecords(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:)#method#private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]
完整签名：private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]；起止行：23–28；访问级别：private；所属类型：DashboardView。
功能与设计目的：应用“当前设备”和端口筛选。
输入参数：分组归档条目。
返回值与错误：筛选后的数组。
实现流程：filter 检查 onlyCurrentDevice 与 archiveDevice；端口过滤要求组内至少一条记录匹配。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.keepVisibleReport()#method#private func keepVisibleReport()</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.moveReports(from:to:)#method#private func moveReports(from source: IndexSet, to destination: Int)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:).closure@entries-filter#closure#closure(entry)#callsite#entries.filter</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：不修改 entries 或视图状态。
并发及生命周期：同步计算。
边界条件：archivePortFilter 为 0 时保留所有端口；未启用设备过滤时忽略 archiveDevice。
算法及性能：O(g×r)，g 为分组数，r 为组记录数；输出 O(g)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-archiveanimation-getter-sig1"></a>
### <code>DashboardView.archiveAnimation</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.archiveAnimation#getter#private var archiveAnimation: Animation? { get }
完整签名：private var archiveAnimation: Animation? { get }；起止行：30–32；访问级别：private；所属类型：DashboardView。
功能与设计目的：读取减动偏好并提供归档列表动画。
输入参数：无。
返回值与错误：Animation?；reduceMotion 时 nil，否则 easeInOut 0.18 秒。
实现流程：根据 accessibilityReduceMotion 分支。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步读取环境值。
边界条件：尊重系统减动偏好。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-movereports-from-to-method-sig1"></a>
### <code>DashboardView.moveReports(from:to:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.moveReports(from:to:)#method#private func moveReports(from source: IndexSet, to destination: Int)
完整签名：private func moveReports(from source: IndexSet, to destination: Int)；起止行：34–41；访问级别：private；所属类型：DashboardView。
功能与设计目的：在当前筛选结果中重排报告，同时保留隐藏报告相对位置。
输入参数：源 IndexSet 和目标索引。
返回值与错误：Void；无错误。
实现流程：取全部 entries；仅重排 filtered 条目；获取可见 ID 顺序；遍历全部条目并替换可见 ID；调用 model.setCaptureReportOrder。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:)#method#private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.moveReports(from:to:).closure@model-setcapturereportorder-entries-map#closure#closure($0)#callsite#model.setCaptureReportOrder(entries.map</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：更新模型报告顺序并触发保存回调。
并发及生命周期：由 SwiftUI List 移动交互调用。
边界条件：ids.next()! 对应可见集合与 reordered 元素数相等的当前构造逻辑。
算法及性能：O(n) 过滤/映射，加 Swift Array move；临时数组和 Set 为 O(n)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-getter-sig1"></a>
### <code>DashboardView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：43–130；访问级别：internal；所属类型：DashboardView。
功能与设计目的：提供侧栏导航、实时监测/归档详情，并同步 PanelModel 状态。
输入参数：SwiftUI 当前环境、model 和 discovery。
返回值与错误：some View；无抛错。
实现流程：求 archiveEntries 和筛选记录；构建 NavigationSplitView；宽度小于 760 选 compact；按 selection 切换 PanelView/CaptureArchiveView；挂载工具栏、onAppear、Published 接收、删除 alert 与过滤状态变化。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail#closure#closure()#callsite#} detail:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@get#closure#closure()#callsite#get:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@message#closure#closure(entry)#callsite#} message:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@navigationsplitview#closure#closure()#callsite#NavigationSplitView</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onappear#closure#closure()#callsite#.onAppear</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onchange-of-archiveportfilter#closure#closure()#callsite#.onChange(of: archivePortFilter)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onchange-of-onlycurrentdevice#closure#closure()#callsite#.onChange(of: onlyCurrentDevice)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captureport#closure#closure(port)#callsite#.onReceive(model.$capturePort)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-capturereportorder#closure#closure($0)#callsite#.onReceive(model.$captureReportOrder)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures#closure#closure(captures)#callsite#.onReceive(model.$captures)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-deviceaddress#closure#closure(address)#callsite#.onReceive(model.$deviceAddress)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion#closure#closure(entry)#callsite#), presenting: pendingDeletion)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@set#closure#closure($0)#callsite#set:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@toolbar#closure#closure()#callsite#.toolbar</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:)#method#private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:)#method#private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.keepVisibleReport()#method#private func keepVisibleReport()</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：修改本地 @ViewState；onAppear 写 model.onShowDashboard；接收 model 发布值；删除按钮调用 model.deleteCapture。
并发及生命周期：SwiftUI 求值及订阅生命周期；onReceive 在主线程更新视图状态。
边界条件：monitor/live 特殊 selection 保留；失效归档选择切到首项；连接设备变化会退出 live。
算法及性能：列表处理随归档条目数线性；SwiftUI 视图树规模随可见分组增长。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-keepvisiblereport-method-sig1"></a>
### <code>DashboardView.keepVisibleReport()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.keepVisibleReport()#method#private func keepVisibleReport()
完整签名：private func keepVisibleReport()；起止行：132–137；访问级别：private；所属类型：DashboardView。
功能与设计目的：筛选条件变化后让当前归档 selection 保持可见。
输入参数：无。
返回值与错误：Void。
实现流程：重算筛选记录；若当前不是 monitor/live 且 ID 不可见，选择首条 ID。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:)#method#private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.keepVisibleReport().closure@if-selection-monitor-selection-live-records-contains-where#closure#closure($0)#callsite#if selection != "monitor", selection != "live", !records.contains(where:</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：可能写 selection。
并发及生命周期：SwiftUI onChange 回调期间同步执行。
边界条件：无记录时 selection 设为 nil。
算法及性能：O(g×r) 过滤。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-method-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:)#method#private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View
完整签名：private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View；起止行：139–216；访问级别：private；所属类型：DashboardView。
功能与设计目的：绘制应用身份、工作区/归档列表、筛选菜单、设备选择和连接状态。
输入参数：已筛选归档条目。
返回值与错误：some View。
实现流程：先绘制图标/标题；List 显示 monitor、live 和报告；配置拖动、筛选、右键删除、双击打开；底部放设备菜单与状态。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：List 绑定 selection；右键菜单写 pendingDeletion；主操作打开报告详情。
并发及生命周期：SwiftUI 视图构建；菜单动作由用户事件触发。
边界条件：无记录显示“暂无记录”；live 项仅在 capturePort 非 nil 时出现。
算法及性能：列表渲染 O(可见报告数)；每行显示记录数与能量摘要。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-makecoordinator-method-sig1"></a>
### <code>CaptureArchiveMenu.makeCoordinator()</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.makeCoordinator()#method#func makeCoordinator() -> Coordinator
完整签名：func makeCoordinator() -> Coordinator；起止行：227–227；访问级别：private；所属类型：CaptureArchiveMenu。
功能与设计目的：创建 NSMenuDelegate/action target 协调对象。
输入参数：无。
返回值与错误：Coordinator。
实现流程：Coordinator(self)。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：建立 Coordinator 对 parent 的引用。
并发及生命周期：随 representable 生命周期由 SwiftUI 创建。
边界条件：父视图值随 updateNSView 更新。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-makensview-context-method-sig1"></a>
### <code>CaptureArchiveMenu.makeNSView(context:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.makeNSView(context:)#method#func makeNSView(context: Context) -> NSPopUpButton
完整签名：func makeNSView(context: Context) -> NSPopUpButton；起止行：229–270；访问级别：private；所属类型：CaptureArchiveMenu。
功能与设计目的：构造端口/设备筛选及报告排序原生弹出菜单。
输入参数：SwiftUI Context，提供 coordinator。
返回值与错误：NSPopUpButton。
实现流程：创建无边框下拉按钮；配置菜单 delegate；建立端口子菜单 0...4；建立设备过滤及日期排序项；挂到按钮。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.selectPort(_:)#method#@objc func selectPort(_ sender: NSMenuItem)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.sortByDate(_:)#method#@objc func sortByDate(_ sender: NSMenuItem)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)#method#@objc func toggleDeviceFilter(_ sender: NSMenuItem)</code>；框架动态调用：SwiftUI NSViewRepresentable 生命周期回调；装配、更新或销毁时触发。
状态与副作用：创建 NSMenu/NSMenuItem 并保存 coordinator 作为 delegate/target。
并发及生命周期：SwiftUI 创建原生视图时执行；delegate 生命周期受 context/coordinator 持有。
边界条件：过滤菜单项目由固定端口数构成。
算法及性能：O(5) 菜单项构造。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-updatensview-context-method-sig1"></a>
### <code>CaptureArchiveMenu.updateNSView(_:context:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.updateNSView(_:context:)#method#func updateNSView(_ view: NSPopUpButton, context: Context)
完整签名：func updateNSView(_ view: NSPopUpButton, context: Context)；起止行：272–274；访问级别：private；所属类型：CaptureArchiveMenu。
功能与设计目的：向既存 coordinator 推送最新 representable 值。
输入参数：NSPopUpButton 与 SwiftUI Context。
返回值与错误：Void。
实现流程：赋 context.coordinator.parent = self。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI NSViewRepresentable 生命周期回调；装配、更新或销毁时触发。
状态与副作用：替换 coordinator.parent。
并发及生命周期：SwiftUI 更新原生视图时执行。
边界条件：按钮菜单对象不重建。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-coordinator-init-initializer-sig1"></a>
### <code>CaptureArchiveMenu.Coordinator.init(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.init(_:)#initializer#init(_ parent: CaptureArchiveMenu)
完整签名：init(_ parent: CaptureArchiveMenu)；起止行：278–278；访问级别：internal；所属类型：CaptureArchiveMenu.Coordinator。
功能与设计目的：保存菜单父值以支持 NSMenuDelegate 和 action。
输入参数：CaptureArchiveMenu。
返回值与错误：Coordinator。
实现流程：赋 parent。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码中未发现独立框架动态回调点。
状态与副作用：持有当前值快照。
并发及生命周期：由 SwiftUI coordinator 生命周期管理。
边界条件：updateNSView 会替换 parent。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-coordinator-menuneedsupdate-method-sig1"></a>
### <code>CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)#method#func menuNeedsUpdate(_ menu: NSMenu)
完整签名：func menuNeedsUpdate(_ menu: NSMenu)；起止行：280–291；访问级别：internal；所属类型：CaptureArchiveMenu.Coordinator。
功能与设计目的：菜单弹出前将 item 勾选/启用状态同步到最新 parent。
输入参数：NSMenu。
返回值与错误：Void。
实现流程：遍历 items；按 selector 更新端口 state、设备过滤 enable/state、日期排序 state。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.selectPort(_:)#method#@objc func selectPort(_ sender: NSMenuItem)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.sortByDate(_:)#method#@objc func sortByDate(_ sender: NSMenuItem)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)#method#@objc func toggleDeviceFilter(_ sender: NSMenuItem)</code>；框架动态调用：AppKit NSMenuDelegate 动态调用；菜单更新时触发。
状态与副作用：修改 NSMenuItem.state/isEnabled。
并发及生命周期：AppKit 菜单即将更新时同步调用。
边界条件：只更新已识别的三个 action。
算法及性能：O(m)，m 为当前菜单项数。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-coordinator-selectport-method-sig1"></a>
### <code>CaptureArchiveMenu.Coordinator.selectPort(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.selectPort(_:)#method#@objc func selectPort(_ sender: NSMenuItem)
完整签名：@objc func selectPort(_ sender: NSMenuItem)；起止行：293–293；访问级别：internal；所属类型：CaptureArchiveMenu.Coordinator。
功能与设计目的：把菜单项 tag 写回端口筛选绑定。
输入参数：NSMenuItem。
返回值与错误：Void。
实现流程：parent.portFilter = sender.tag。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)#method#func menuNeedsUpdate(_ menu: NSMenu)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.makeNSView(context:)#method#func makeNSView(context: Context) -> NSPopUpButton</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit selector 动态派发；对应通知或控件事件发生时触发。
状态与副作用：触发上层 archivePortFilter 状态变化。
并发及生命周期：菜单 action 主线程调用。
边界条件：tag 由 makeNSView 写为 0...4。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-coordinator-toggledevicefilter-method-sig1"></a>
### <code>CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)#method#@objc func toggleDeviceFilter(_ sender: NSMenuItem)
完整签名：@objc func toggleDeviceFilter(_ sender: NSMenuItem)；起止行：294–294；访问级别：internal；所属类型：CaptureArchiveMenu.Coordinator。
功能与设计目的：切换只显示当前设备绑定值。
输入参数：NSMenuItem，方法不读取 sender。
返回值与错误：Void。
实现流程：parent.onlyCurrentDevice.toggle()。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)#method#func menuNeedsUpdate(_ menu: NSMenu)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.makeNSView(context:)#method#func makeNSView(context: Context) -> NSPopUpButton</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit selector 动态派发；对应通知或控件事件发生时触发。
状态与副作用：触发归档过滤与 selection 更新。
并发及生命周期：菜单 action 主线程调用。
边界条件：menuNeedsUpdate 在无设备时禁用该项。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-capturearchivemenu-coordinator-sortbydate-method-sig1"></a>
### <code>CaptureArchiveMenu.Coordinator.sortByDate(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.sortByDate(_:)#method#@objc func sortByDate(_ sender: NSMenuItem)
完整签名：@objc func sortByDate(_ sender: NSMenuItem)；起止行：295–295；访问级别：internal；所属类型：CaptureArchiveMenu.Coordinator。
功能与设计目的：请求父视图恢复按日期排序。
输入参数：NSMenuItem，方法不读取 sender。
返回值与错误：Void。
实现流程：调用 parent.onSort。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)#method#func menuNeedsUpdate(_ menu: NSMenu)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#CaptureArchiveMenu.makeNSView(context:)#method#func makeNSView(context: Context) -> NSPopUpButton</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：AppKit selector 动态派发；对应通知或控件事件发生时触发。
状态与副作用：更新 PanelModel.captureReportOrder。
并发及生命周期：菜单 action 主线程触发父闭包。
边界条件：恢复顺序由外层回调设为空数组。
算法及性能：O(1)，排序实际工作在读取归档时。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-getter-sig1"></a>
### <code>DashboardToolbar.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body#getter#var body: some ToolbarContent { get }
完整签名：var body: some ToolbarContent { get }；起止行：302–325；访问级别：private；所属类型：DashboardToolbar。
功能与设计目的：根据采集状态显示开始/结束采集、重新连接和设备设置。
输入参数：model 的 Published 状态。
返回值与错误：some ToolbarContent。
实现流程：capturePort 非 nil 时显示 stop，否则显示 start 并按连接状态禁用；重新连接按设备启用状态禁用；设置按钮调用 onShowSettings。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction#closure#closure()#callsite#ToolbarItemGroup(placement: .primaryAction)</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：按钮动作调用模型回调。
并发及生命周期：SwiftUI toolbar 生命周期。
边界条件：未连接不能启动采集；未启用设备不能重连。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardsidebarstatus-body-getter-sig1"></a>
### <code>DashboardSidebarStatus.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：331–351；访问级别：private；所属类型：DashboardSidebarStatus。
功能与设计目的：显示蓝牙连接灯、连接文案及固件/接收状态。
输入参数：PanelModel.snapshot。
返回值与错误：some View。
实现流程：按 connected 选择颜色/状态；firmware 有值显示版本，否则显示接收实时数据或快照 status；顶部叠 Divider。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@overlay-alignment-top#closure#closure()#callsite#.overlay(alignment: .top)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：只读 model。
并发及生命周期：SwiftUI 依赖 @ObservedObject 更新。
边界条件：固件字段 nil 时依连接状态选择提示。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

## 闭包实现体

<a id="sym-dashboardview-dashboardview-archiveentries-closure-captureresult-orderedarchivegroups-archivecaptures-by-archiveorder-map-closure-sig1"></a>
### <code>DashboardView.archiveEntries.closure@captureresult-orderedarchivegroups-archivecaptures-by-archiveorder-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.archiveEntries.closure@captureresult-orderedarchivegroups-archivecaptures-by-archiveorder-map#closure#closure($0)#callsite#CaptureResult.orderedArchiveGroups(archiveCaptures, by: archiveOrder).map
完整签名：closure($0)；源码闭包类型：([CaptureResult]) -> CaptureArchiveEntry；起止行：20–20；访问级别：private；所属类型/上下文：DashboardView.archiveEntries。
功能与设计目的：父实现体为 DashboardView.archiveEntries；语法位置为 orderedArchiveGroups.map；序号 1；每个分组映射时触发。
输入参数：一组 CaptureResult；捕获无额外状态。
返回值与错误：CaptureArchiveEntry。
实现流程：将 records 传给 CaptureArchiveEntry.init。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.archiveEntries#getter#private var archiveEntries: [CaptureArchiveEntry] { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：分组内容为空与否由 orderedArchiveGroups 决定。
算法及性能：O(g) 构造条目。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-filteredarchiverecords-closure-entries-filter-closure-sig1"></a>
### <code>DashboardView.filteredArchiveRecords(_:).closure@entries-filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:).closure@entries-filter#closure#closure(entry)#callsite#entries.filter
完整签名：closure(entry)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> Bool；起止行：24–27；访问级别：private；所属类型/上下文：DashboardView.filteredArchiveRecords(_:)。
功能与设计目的：父实现体为 filteredArchiveRecords；语法位置为 entries.filter；触发为筛选每个组；捕获 onlyCurrentDevice、archiveDevice、archivePortFilter。
输入参数：CaptureArchiveEntry。
返回值与错误：Bool。
实现流程：先判设备过滤，再判该组是否含指定端口。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:)#method#private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:).closure@entries-filter.closure@archiveportfilter-0-entry-records-contains#closure#closure($0)#callsite#(archivePortFilter == 0 || entry.records.contains</code>；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：逻辑使用短路；filter 为零时不要求端口匹配。
算法及性能：每组 O(r)，总 O(g×r)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-filteredarchiverecords-closure-entries-filter-closure-archiveportfilter-0-entry-records-contains-closure-sig1"></a>
### <code>DashboardView.filteredArchiveRecords(_:).closure@entries-filter.closure@archiveportfilter-0-entry-records-contains</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:).closure@entries-filter.closure@archiveportfilter-0-entry-records-contains#closure#closure($0)#callsite#(archivePortFilter == 0 || entry.records.contains
完整签名：closure($0)；源码闭包类型：(_ record: CaptureResult) -> Bool；起止行：26–26；访问级别：private；所属类型/上下文：DashboardView.filteredArchiveRecords(_:).closure@entries-filter。
功能与设计目的：父实现体为 filteredArchiveRecords；语法位置为 filter 谓词中的 records.contains；端口过滤打开时触发；捕获 archivePortFilter。
输入参数：组内 CaptureResult。
返回值与错误：Bool，portIndex 相等时 true。
实现流程：比较 record.portIndex 与过滤端口。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.filteredArchiveRecords(_:).closure@entries-filter#closure#closure(entry)#callsite#entries.filter</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：端口过滤关闭时外层短路跳过。
算法及性能：O(r) 最坏。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-movereports-from-to-closure-model-setcapturereportorder-entries-map-closure-sig1"></a>
### <code>DashboardView.moveReports(from:to:).closure@model-setcapturereportorder-entries-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.moveReports(from:to:).closure@model-setcapturereportorder-entries-map#closure#closure($0)#callsite#model.setCaptureReportOrder(entries.map
完整签名：closure($0)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> String；起止行：40–40；访问级别：private；所属类型/上下文：DashboardView.moveReports(from:to:)。
功能与设计目的：父实现体为 DashboardView.moveReports；语法位置为 reordered.map；移动完成后构造完整排序 ID。
输入参数：重排后条目；捕获 visible 与 ids iterator。
返回值与错误：可见条目取 ids.next()，隐藏条目保留原 id。
实现流程：按 visible.contains(entry.id) 选择新 ID 或原 ID。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.moveReports(from:to:)#method#private func moveReports(from source: IndexSet, to destination: Int)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：消耗 ids iterator。
并发及生命周期：同步未逃逸。
边界条件：ids 与可见重排数组来自同一 reordered。
算法及性能：O(n)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-navigationsplitview-closure-sig1"></a>
### <code>DashboardView.body.closure@navigationsplitview</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@navigationsplitview#closure#closure()#callsite#NavigationSplitView
完整签名：closure()；源码闭包类型：() -> some View；起止行：46–49；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：父实现体为 DashboardView.body；语法位置为 NavigationSplitView 左侧构建器；创建导航侧栏。
输入参数：无；捕获 records。
返回值与错误：sidebar View。
实现流程：调用 dashboardSidebar(records:) 并设置列宽约束。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：构建视图树。
并发及生命周期：SwiftUI ViewBuilder 动态求值。
边界条件：列宽 min 146、ideal 230、max 280。
算法及性能：视图规模随报告数增长。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-detail-closure-sig1"></a>
### <code>DashboardView.body.closure@detail</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail#closure#closure()#callsite#} detail:
完整签名：closure()；源码闭包类型：() -> some View；起止行：49–66；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：父实现体为 DashboardView.body；语法位置为 detail builder；构造当前详情区。
输入参数：无；捕获 model、discovery、selection、records。
返回值与错误：some View。
实现流程：GeometryReader 计算 compact；selection 为 monitor 时创建 PanelView，否则 CaptureArchiveView；外层 frame/background。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：构建视图，无业务状态写入。
并发及生命周期：SwiftUI ViewBuilder 求值。
边界条件：compact 阈值 760；detail 宽度减去边距。
算法及性能：O(1) 分支，子视图成本由列表/面板决定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-detail-closure-geometryreader-closure-sig1"></a>
### <code>DashboardView.body.closure@detail.closure@geometryreader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader
完整签名：closure(geometry)；源码闭包类型：(_ geometry: GeometryProxy) -> some View；起止行：50–64；访问级别：internal；所属类型/上下文：DashboardView.body.closure@detail。
功能与设计目的：父实现体为 DashboardView.body；读取 detail 可用宽度并形成内容容器。
输入参数：GeometryProxy；捕获 selection、model、discovery、records。
返回值与错误：some View。
实现流程：width < 760 得 compact；创建 Group 内容并铺满。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail#closure#closure()#callsite#} detail:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail.closure@geometryreader.closure@group#closure#closure()#callsite#Group</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无状态写入。
并发及生命周期：布局变化时 SwiftUI 重算。
边界条件：availableWidth = geometry.width - 24（紧凑）或 -56（宽屏）。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-detail-closure-geometryreader-closure-group-closure-sig1"></a>
### <code>DashboardView.body.closure@detail.closure@geometryreader.closure@group</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail.closure@geometryreader.closure@group#closure#closure()#callsite#Group
完整签名：closure()；源码闭包类型：() -> some View；起止行：52–62；访问级别：internal；所属类型/上下文：DashboardView.body.closure@detail.closure@geometryreader。
功能与设计目的：按 selection 选择监测页或报告详情。
输入参数：无；捕获 selection、compact、geometry、model、discovery、records。
返回值与错误：some View。
实现流程：monitor 创建 PanelView 并设横向/纵向 padding；其他 selection 创建 CaptureArchiveView；撑满可用区域。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@detail.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无状态写入。
并发及生命周期：SwiftUI 构建。
边界条件：selection 字符串决定页类型。
算法及性能：O(1) 分支。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-toolbar-closure-sig1"></a>
### <code>DashboardView.body.closure@toolbar</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@toolbar#closure#closure()#callsite#.toolbar
完整签名：closure()；源码闭包类型：() -> some ToolbarContent；起止行：72–72；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：父实现体为 DashboardView.body；提供 DashboardToolbar 内容。
输入参数：无；捕获 model。
返回值与错误：ToolbarContent。
实现流程：构造 DashboardToolbar(model:)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：SwiftUI toolbar builder。
边界条件：随 model 状态重建。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onappear-closure-sig1"></a>
### <code>DashboardView.body.closure@onappear</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onappear#closure#closure()#callsite#.onAppear
完整签名：closure()；源码闭包类型：() -> Void；起止行：73–92；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：窗口视图出现时同步归档快照并安装打开窗口回调。
输入参数：无；捕获 model 与 openWindow。
返回值与错误：Void。
实现流程：复制 captures/order/capturePort/deviceAddress；构造 dashboardModel/openDashboardWindow 局部引用；设置 model.onShowDashboard。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onappear.closure@dashboardmodel-onshowdashboard#closure#closure()#callsite#dashboardModel.onShowDashboard =</code>；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：写本地 @ViewState 并覆盖 model.onShowDashboard。
并发及生命周期：窗口出现时框架调用；保存的回调在之后可调用。
边界条件：只在视图出现时初始化该批本地状态。
算法及性能：O(n) 复制归档/排序数组。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onappear-closure-dashboardmodel-onshowdashboard-closure-sig1"></a>
### <code>DashboardView.body.closure@onappear.closure@dashboardmodel-onshowdashboard</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onappear.closure@dashboardmodel-onshowdashboard#closure#closure()#callsite#dashboardModel.onShowDashboard =
完整签名：closure()；源码闭包类型：() -> Void；起止行：80–91；访问级别：internal；所属类型/上下文：DashboardView.body.closure@onappear。
功能与设计目的：父实现体为 DashboardView.body；存入 PanelModel.onShowDashboard，响应“打开独立监测窗口”。
输入参数：无；弱捕获 dashboardModel，强捕获 openDashboardWindow。
返回值与错误：Void。
实现流程：dashboardModel 存在时同步 snapshot/error/portFeedback/busy/capture 状态；调用 openWindow(id: monitor)；激活 NSApp。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onappear#closure#closure()#callsite#.onAppear</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：覆盖模型快照并打开/激活 monitor 窗口。
并发及生命周期：UI action 同步执行；weak 捕获避免回调反向持有 PanelModel。
边界条件：dashboardModel 已释放时提前返回。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-captures-closure-sig1"></a>
### <code>DashboardView.body.closure@onreceive-model-captures</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures#closure#closure(captures)#callsite#.onReceive(model.$captures)
完整签名：closure(captures)；源码闭包类型：([CaptureResult]) -> Void；起止行：93–105；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：父实现体为 DashboardView.body；接收归档更新并修复失效 selection。
输入参数：最新 captures；捕获 archiveCaptures、selection、过滤状态。
返回值与错误：Void。
实现流程：比对旧/新 archiveGroupID；删除分组时 withAnimation 替换数组，否则直接赋值；重算可见记录；非 monitor/live 的无效 selection 选首项。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures.closure@if-selection-monitor-selection-live-records-contains-where#closure#closure($0)#callsite#if selection != "monitor", selection != "live", !records.contains(where:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures.closure@withanimation-archiveanimation#closure#closure()#callsite#withAnimation(archiveAnimation)</code>；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：更新 archiveCaptures、selection。
并发及生命周期：SwiftUI Published 订阅回调。
边界条件：动画仅在旧 ID 不再为新 ID 子集时启用。
算法及性能：O(n) 建 Set/比较，过滤再 O(g×r)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-captures-closure-withanimation-archiveanimation-closure-sig1"></a>
### <code>DashboardView.body.closure@onreceive-model-captures.closure@withanimation-archiveanimation</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures.closure@withanimation-archiveanimation#closure#closure()#callsite#withAnimation(archiveAnimation)
完整签名：closure()；源码闭包类型：() -> Void；起止行：97–97；访问级别：internal；所属类型/上下文：DashboardView.body.closure@onreceive-model-captures。
功能与设计目的：在删除分组时以 archiveAnimation 更新 archiveCaptures。
输入参数：无；捕获 captures 与 self 状态。
返回值与错误：Void。
实现流程：archiveCaptures = captures。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures#closure#closure(captures)#callsite#.onReceive(model.$captures)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI withAnimation 闭包；父事件执行动画更改时触发。
状态与副作用：替换本地 captures。
并发及生命周期：同步执行在 Published 接收回调。
边界条件：只在旧归档 ID 有移除时运行。
算法及性能：数组赋值 O(n)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-captures-closure-if-selection-monitor-selection-live-records-contains-where-closure-sig1"></a>
### <code>DashboardView.body.closure@onreceive-model-captures.closure@if-selection-monitor-selection-live-records-contains-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures.closure@if-selection-monitor-selection-live-records-contains-where#closure#closure($0)#callsite#if selection != "monitor", selection != "live", !records.contains(where:
完整签名：closure($0)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> Bool；起止行：102–102；访问级别：internal；所属类型/上下文：DashboardView.body.closure@onreceive-model-captures。
功能与设计目的：判定当前 selection 是否仍在可见归档里。
输入参数：CaptureArchiveEntry；捕获 selection。
返回值与错误：Bool。
实现流程：比较 entry.id 与 selection。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captures#closure#closure(captures)#callsite#.onReceive(model.$captures)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：仅 selection 非 monitor/live 时所在外层分支执行。
算法及性能：O(g)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-capturereportorder-closure-sig1"></a>
### <code>DashboardView.body.closure@onreceive-model-capturereportorder</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-capturereportorder#closure#closure($0)#callsite#.onReceive(model.$captureReportOrder)
完整签名：closure($0)；源码闭包类型：([String]) -> Void；起止行：106–106；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：父实现体为 DashboardView.body；接收模型报告顺序变化。
输入参数：新 ID 顺序；捕获 archiveOrder。
返回值与错误：Void。
实现流程：archiveOrder = order。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：替换本地排序数组。
并发及生命周期：Published 订阅回调。
边界条件：无。
算法及性能：O(n) 数组赋值。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-deviceaddress-closure-sig1"></a>
### <code>DashboardView.body.closure@onreceive-model-deviceaddress</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-deviceaddress#closure#closure(address)#callsite#.onReceive(model.$deviceAddress)
完整签名：closure(address)；源码闭包类型：( String) -> Void；起止行：107–113；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：同步当前设备筛选状态并处理 live 导航。
输入参数：设备地址；捕获 archiveDevice、selection、onlyCurrentDevice。
返回值与错误：Void。
实现流程：相同地址直接返回；更新 archiveDevice；live selection 切回 monitor；地址空时关闭 onlyCurrentDevice；筛选开启时 keepVisibleReport。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：改变 archiveDevice、selection、onlyCurrentDevice。
并发及生命周期：Published 订阅回调。
边界条件：地址相同不重复计算。
算法及性能：最多执行一次 O(g×r) 过滤。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onreceive-model-captureport-closure-sig1"></a>
### <code>DashboardView.body.closure@onreceive-model-captureport</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onreceive-model-captureport#closure#closure(port)#callsite#.onReceive(model.$capturePort)
完整签名：closure(port)；源码闭包类型：( Int?) -> Void；起止行：114–118；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：同步采集端口并在采集开始/结束时切换页面。
输入参数：可选端口；捕获 selection。
返回值与错误：Void。
实现流程：写 activeCapturePort；有端口选 live；结束时若当前 live 切到首个筛选归档。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：更新 activeCapturePort 与 selection。
并发及生命周期：Published 订阅回调。
边界条件：停止采集时没有归档会令 selection 为 nil。
算法及性能：结束采集分支过滤 O(g×r)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-get-closure-sig1"></a>
### <code>DashboardView.body.closure@get</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@get#closure#closure()#callsite#get:
完整签名：closure()；源码闭包类型：() -> Bool；起止行：120–120；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：父实现体为 DashboardView.body；由 pendingDeletion 是否存在决定 alert 展示。
输入参数：无；捕获 pendingDeletion。
返回值与错误：Bool。
实现流程：返回 pendingDeletion != nil。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：SwiftUI 读取绑定时同步调用。
边界条件：nil 表示隐藏。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-set-closure-sig1"></a>
### <code>DashboardView.body.closure@set</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@set#closure#closure($0)#callsite#set:
完整签名：closure($0)；源码闭包类型：(_ presented: Bool) -> Void；起止行：121–121；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：用户/SwiftUI 关闭 alert 时清空待删除条目。
输入参数：presented。
返回值与错误：Void。
实现流程：仅 presented 为 false 时 pendingDeletion = nil。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：清除 pendingDeletion。
并发及生命周期：同步绑定写入。
边界条件：true 不修改 pendingDeletion。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-sig1"></a>
### <code>DashboardView.body.closure@presenting-pendingdeletion</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion#closure#closure(entry)#callsite#), presenting: pendingDeletion)
完整签名：closure(entry)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> some View；起止行：122–125；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：构造删除确认的取消与删除操作。
输入参数：正在呈现的条目。
返回值与错误：some View。
实现流程：取消按钮无动作；删除按钮调用 model.deleteCapture(entry.records)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion.closure@button-role-cancel#closure#closure()#callsite#Button("取消", role: .cancel) {}</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion.closure@button-role-destructive-model#closure#closure()#callsite#Button("删除报告", role: .destructive) { model.</code>；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：确认后异步删除归档文件并更新模型。
并发及生命周期：alert 展示期间由框架构建；按钮动作由用户触发。
边界条件：仅 presenting 条目非 nil 时呈现。
算法及性能：O(1) 构建；删除复杂度由 PanelModel 执行。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-button-role-cancel-closure-sig1"></a>
### <code>DashboardView.body.closure@presenting-pendingdeletion.closure@button-role-cancel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion.closure@button-role-cancel#closure#closure()#callsite#Button("取消", role: .cancel) {}
完整签名：closure()；源码闭包类型：() -> Void；起止行：123–123；访问级别：internal；所属类型/上下文：DashboardView.body.closure@presenting-pendingdeletion。
功能与设计目的：取消删除确认。
输入参数：无；无捕获。
返回值与错误：Void。
实现流程：空操作，由系统关闭 alert。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion#closure#closure(entry)#callsite#), presenting: pendingDeletion)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：本闭包无模型写入。
并发及生命周期：用户点按时同步执行。
边界条件：只提供取消选项。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-button-role-destructive-model-closure-sig1"></a>
### <code>DashboardView.body.closure@presenting-pendingdeletion.closure@button-role-destructive-model</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion.closure@button-role-destructive-model#closure#closure()#callsite#Button("删除报告", role: .destructive) { model.
完整签名：closure()；源码闭包类型：() -> Void；起止行：124–124；访问级别：internal；所属类型/上下文：DashboardView.body.closure@presenting-pendingdeletion。
功能与设计目的：确认后删除该归档组所有端口记录。
输入参数：无；捕获 model 与 entry。
返回值与错误：Void。
实现流程：model.deleteCapture(entry.records)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@presenting-pendingdeletion#closure#closure(entry)#callsite#), presenting: pendingDeletion)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：安排异步文件删除和模型归档更新。
并发及生命周期：用户确认时调用；被调者切换 capturesQueue。
边界条件：目标来自当前 pendingDeletion。
算法及性能：条数随组记录数变化。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-message-closure-sig1"></a>
### <code>DashboardView.body.closure@message</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@message#closure#closure(entry)#callsite#} message:
完整签名：closure(entry)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> some View；起止行：125–127；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：显示待删设备、时间范围和端口名单。
输入参数：CaptureArchiveEntry。
返回值与错误：Text View。
实现流程：格式化 deviceLabel、periodText、portName 列表。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：portName 数组可空。
算法及性能：O(组内记录数) 拼接。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onchange-of-archiveportfilter-closure-sig1"></a>
### <code>DashboardView.body.closure@onchange-of-archiveportfilter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onchange-of-archiveportfilter#closure#closure()#callsite#.onChange(of: archivePortFilter)
完整签名：closure()；源码闭包类型：(_ oldValue: Int, _ newValue: Int) -> Void；起止行：128–128；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：端口过滤变化后保持当前归档选择可见。
输入参数：旧值、新值；均未读取。
返回值与错误：Void。
实现流程：调用 keepVisibleReport。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：可能更新 selection。
并发及生命周期：SwiftUI 状态变化回调。
边界条件：过滤状态变化时触发。
算法及性能：最多 O(g×r)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-body-closure-onchange-of-onlycurrentdevice-closure-sig1"></a>
### <code>DashboardView.body.closure@onchange-of-onlycurrentdevice</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body.closure@onchange-of-onlycurrentdevice#closure#closure()#callsite#.onChange(of: onlyCurrentDevice)
完整签名：closure()；源码闭包类型：(_ oldValue: Bool, _ newValue: Bool) -> Void；起止行：129–129；访问级别：internal；所属类型/上下文：DashboardView.body。
功能与设计目的：设备过滤变化后保持当前归档选择可见。
输入参数：旧/新布尔值，未读取。
返回值与错误：Void。
实现流程：调用 keepVisibleReport。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：可能更新 selection。
并发及生命周期：SwiftUI 状态变化回调。
边界条件：过滤状态变化时触发。
算法及性能：最多 O(g×r)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-keepvisiblereport-closure-if-selection-monitor-selection-live-records-contains-where-closure-sig1"></a>
### <code>DashboardView.keepVisibleReport().closure@if-selection-monitor-selection-live-records-contains-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.keepVisibleReport().closure@if-selection-monitor-selection-live-records-contains-where#closure#closure($0)#callsite#if selection != "monitor", selection != "live", !records.contains(where:
完整签名：closure($0)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> Bool；起止行：134–134；访问级别：private；所属类型/上下文：DashboardView.keepVisibleReport()。
功能与设计目的：判定 selection 是否仍在筛选结果中。
输入参数：CaptureArchiveEntry；捕获 selection。
返回值与错误：Bool，ID 相等时 true。
实现流程：比较 entry.id 与 selection。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.keepVisibleReport()#method#private func keepVisibleReport()</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：monitor/live 由外层 if 跳过。
算法及性能：O(g)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-11-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11#closure#closure()#callsite#HStack(spacing: 11)
完整签名：closure()；源码闭包类型：() -> some View；起止行：141–151；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0。
功能与设计目的：父实现体为 dashboardSidebar；语法位置为应用身份 HStack；显示应用图标、名称和副标题。
输入参数：无；捕获 BuildInfo 与 NSApp。
返回值与错误：some View。
实现流程：构造图标与两行文案。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11.closure@vstack-alignment-leading-spacing-2#closure#closure()#callsite#VStack(alignment: .leading, spacing: 2)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定图标尺寸 38。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-hstack-spacing-11-closure-vstack-alignment-leading-spacing-2-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11.closure@vstack-alignment-leading-spacing-2</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11.closure@vstack-alignment-leading-spacing-2#closure#closure()#callsite#VStack(alignment: .leading, spacing: 2)
完整签名：closure()；源码闭包类型：() -> some View；起止行：147–150；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11。
功能与设计目的：父实现体为 dashboardSidebar；语法位置为图标旁 VStack；构造名称和副标题。
输入参数：无；捕获 BuildInfo.appName/appSubtitle。
返回值与错误：some View。
实现流程：输出两行 Text 并设字体。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@hstack-spacing-11#closure#closure()#callsite#HStack(spacing: 11)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：静态应用信息。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation#closure#closure()#callsite#List(selection: $selection.animation(archiveAnimation))
完整签名：closure()；源码闭包类型：() -> some View；起止行：156–200；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0。
功能与设计目的：父实现体为 dashboardSidebar；建立工作区、采集记录列表及过滤菜单。
输入参数：无；捕获 selection、activeCapturePort、records、archiveOrder、model。
返回值与错误：some View。
实现流程：先建 monitor Section；按条件建 live 行；ForEach records 构造报告；空列表时显示提示；header 建筛选按钮。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header#closure#closure()#callsite#} header:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section#closure#closure()#callsite#Section</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section#closure#closure()#callsite#Section("工作区") {</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：List selection 绑定；拖动回调 moveReports。
并发及生命周期：SwiftUI list builder。
边界条件：记录空时给提示；live 行按 capturePort 出现。
算法及性能：O(可见报告数)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-section-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section#closure#closure()#callsite#Section("工作区") {
完整签名：closure()；源码闭包类型：() -> some View；起止行：157–161；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation。
功能与设计目的：父实现体为 dashboardSidebar；定义工作区实时监测项。
输入参数：无；捕获 selection binding。
返回值与错误：some View。
实现流程：创建实时监测 Label，tag monitor。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation#closure#closure()#callsite#List(selection: $selection.animation(archiveAnimation))</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：List 选择该项时写 selection。
并发及生命周期：SwiftUI 构建。
边界条件：固定一项。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-section-closure-sig2"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section#closure#closure()#callsite#Section
完整签名：closure()；源码闭包类型：() -> some View；起止行：162–189；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation。
功能与设计目的：父实现体为 dashboardSidebar；呈现 live 采集和归档报告记录。
输入参数：无；捕获 activeCapturePort、records。
返回值与错误：some View。
实现流程：live 条件行；报告 ForEach；空态文案；配置 onMove。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation#closure#closure()#callsite#List(selection: $selection.animation(archiveAnimation))</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records#closure#closure(entry)#callsite#ForEach(records)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：报告拖动会更新模型排序。
并发及生命周期：SwiftUI 构建。
边界条件：records 空显示“暂无记录”。
算法及性能：O(records.count)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-section-closure-foreach-records-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records#closure#closure(entry)#callsite#ForEach(records)
完整签名：closure(entry)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> some View；起止行：168–184；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section。
功能与设计目的：父实现体为 dashboardSidebar；为每个归档组生成一行 Label。
输入参数：CaptureArchiveEntry；捕获 Theme、selection view。
返回值与错误：some View。
实现流程：标题、时间范围、图标；补充 help/accessibility label；tag entry.id。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section#closure#closure()#callsite#Section</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@icon#closure#closure()#callsite#} icon:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label#closure#closure()#callsite#Label</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：行选择写 List selection。
并发及生命周期：SwiftUI 按可见/标识重用行。
边界条件：title/timeRange 各限一行。
算法及性能：每项 O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-section-closure-foreach-records-closure-label-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label#closure#closure()#callsite#Label
完整签名：closure()；源码闭包类型：() -> some View；起止行：169–177；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records。
功能与设计目的：父实现体为 dashboardSidebar；构建报告标题和日期时间范围。
输入参数：无；捕获 entry。
返回值与错误：some View。
实现流程：VStack 内依次输出 title 和 timeRange。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records#closure#closure(entry)#callsite#ForEach(records)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label.closure@vstack-alignment-leading-spacing-3#closure#closure()#callsite#VStack(alignment: .leading, spacing: 3)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：文本单行截断。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-section-closure-foreach-records-closure-label-closure-vstack-alignment-leading-spacing-3-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label.closure@vstack-alignment-leading-spacing-3</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label.closure@vstack-alignment-leading-spacing-3#closure#closure()#callsite#VStack(alignment: .leading, spacing: 3)
完整签名：closure()；源码闭包类型：() -> some View；起止行：170–176；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label。
功能与设计目的：父实现体为 dashboardSidebar；组合每行两段文字。
输入参数：无；捕获 entry.title/timeRange。
返回值与错误：some View。
实现流程：标题中等字重；时间范围使用等宽数字和 secondary。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@label#closure#closure()#callsite#Label</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：标题与时间范围均单行。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-section-closure-foreach-records-closure-icon-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@icon</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records.closure@icon#closure#closure()#callsite#} icon:
完整签名：closure()；源码闭包类型：() -> some View；起止行：177–179；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records。
功能与设计目的：父实现体为 dashboardSidebar；提供归档波形图标。
输入参数：无；无状态捕获。
返回值与错误：some View。
实现流程：Image(systemName: waveform.path)，secondary 色。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@section.closure@foreach-records#closure#closure(entry)#callsite#ForEach(records)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定 SF Symbol。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-header-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header#closure#closure()#callsite#} header:
完整签名：closure()；源码闭包类型：() -> some View；起止行：189–199；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation。
功能与设计目的：父实现体为 dashboardSidebar；显示记录数量和过滤/排序菜单按钮。
输入参数：无；捕获 records、archiveDevice、archiveOrder。
返回值与错误：some View。
实现流程：显示“采集记录·数量”；创建 CaptureArchiveMenu 并传绑定、设备存在状态、排序状态和排序回调。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation#closure#closure()#callsite#List(selection: $selection.animation(archiveAnimation))</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack#closure#closure()#callsite#HStack</code>；框架动态调用：源码调用点动态执行者未找到；调用点见 Symbol_ID qualified name。
状态与副作用：菜单筛选通过 Binding 写父状态；排序回调清空 model 顺序。
并发及生命周期：SwiftUI 构建和菜单事件。
边界条件：按钮固定 28×22。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-list-selection-selection-animation-archiveanimation-closure-header-closure-hstack-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack#closure#closure()#callsite#HStack
完整签名：closure()；源码闭包类型：() -> Void；起止行：190–198；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header。
功能与设计目的：恢复日期排序默认顺序。
输入参数：无；捕获 model。
返回值与错误：Void。
实现流程：model.setCaptureReportOrder([])。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header#closure#closure()#callsite#} header:</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@list-selection-selection-animation-archiveanimation.closure@header.closure@hstack.closure@hasselecteddevice-archivedevice-isempty-sortedbydate-archiveorder-isempty#closure#closure()#callsite#hasSelectedDevice: !archiveDevice.isEmpty, sortedByDate: archiveOrder.isEmpty)</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：写排序数组并触发设置持久化回调。
并发及生命周期：菜单 action 期间同步调用。
边界条件：空数组代表默认日期顺序。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-contextmenu-forselectiontype-string-self-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self#closure#closure(ids)#callsite#.contextMenu(forSelectionType: String.self)
完整签名：closure(ids)；源码闭包类型：( Set<String>) -> some View；起止行：201–205；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0。
功能与设计目的：为当前选中报告提供删除菜单。
输入参数：选中 ID 集合；捕获 records。
返回值与错误：some View。
实现流程：首个匹配 entry 存在时显示破坏性删除按钮，并把 entry 赋给 pendingDeletion。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self.closure@button-role-destructive-pendingdelet#closure#closure()#callsite#Button("删除本次报告…", role: .destructive) { pendingDelet</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self.closure@if-let-entry-records-first-where#closure#closure($0)#callsite#if let entry = records.first(where:</code>；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：写 pendingDeletion，随后由 alert 展示确认。
并发及生命周期：用户右键/菜单事件触发。
边界条件：没有匹配条目时不显示按钮。
算法及性能：O(g) 查找。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-contextmenu-forselectiontype-string-self-closure-if-let-entry-records-first-where-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self.closure@if-let-entry-records-first-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self.closure@if-let-entry-records-first-where#closure#closure($0)#callsite#if let entry = records.first(where:
完整签名：closure($0)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> Bool；起止行：202–202；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self。
功能与设计目的：父实现体为 dashboardSidebar；语法位置为 contextMenu 中 records.first(where:)；查询选中 ID。
输入参数：CaptureArchiveEntry；捕获 ids。
返回值与错误：Bool，ids 含 entry.id 时 true。
实现流程：调用 Set.contains。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self#closure#closure(ids)#callsite#.contextMenu(forSelectionType: String.self)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：只取第一条匹配项。
算法及性能：O(g)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-contextmenu-forselectiontype-string-self-closure-button-role-destructive-pendingdelet-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self.closure@button-role-destructive-pendingdelet</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self.closure@button-role-destructive-pendingdelet#closure#closure()#callsite#Button("删除本次报告…", role: .destructive) { pendingDelet
完整签名：closure()；源码闭包类型：() -> Void；起止行：203–203；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self。
功能与设计目的：父实现体为 dashboardSidebar；标记选中 entry 待确认删除。
输入参数：无；捕获 entry。
返回值与错误：Void。
实现流程：pendingDeletion = entry。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@contextmenu-forselectiontype-string-self#closure#closure(ids)#callsite#.contextMenu(forSelectionType: String.self)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：呈现后续 alert。
并发及生命周期：用户菜单动作触发。
边界条件：entry 已由前置 first(where:) 确认存在。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-primaryaction-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction#closure#closure(ids)#callsite#} primaryAction:
完整签名：closure(ids)；源码闭包类型：( Set<String>) -> Void；起止行：205–209；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0。
功能与设计目的：双击/主操作时打开选中归档详情。
输入参数：选中 ID 集合；捕获 records。
返回值与错误：Void。
实现流程：找首个匹配 entry；调用 CaptureResultController.shared.show(record, records:)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0#closure#closure()#callsite#VStack(alignment: .leading, spacing: 0)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction.closure@if-let-entry-records-first-where#closure#closure($0)#callsite#if let entry = records.first(where:</code>；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：展示报告详情窗口。
并发及生命周期：用户主操作触发。
边界条件：找不到匹配项时无操作。
算法及性能：O(g) 查找。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-primaryaction-closure-if-let-entry-records-first-where-closure-sig1"></a>
### <code>DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction.closure@if-let-entry-records-first-where</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction.closure@if-let-entry-records-first-where#closure#closure($0)#callsite#if let entry = records.first(where:
完整签名：closure($0)；源码闭包类型：(_ entry: CaptureArchiveEntry) -> Bool；起止行：206–206；访问级别：private；所属类型/上下文：DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction。
功能与设计目的：父实现体为 dashboardSidebar；语法位置为 primaryAction 的 records.first(where:)。
输入参数：CaptureArchiveEntry；捕获 ids。
返回值与错误：Bool。
实现流程：判断 ids.contains(entry.id)。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0.closure@primaryaction#closure#closure(ids)#callsite#} primaryAction:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：首个匹配项。
算法及性能：O(g)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-sig1"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction#closure#closure()#callsite#ToolbarItemGroup(placement: .primaryAction)
完整签名：closure()；源码闭包类型：() -> some View；起止行：303–324；访问级别：private；所属类型/上下文：DashboardToolbar.body。
功能与设计目的：父实现体为 DashboardToolbar.body；按 capturePort 状态构造 toolbar items。
输入参数：无；捕获 model。
返回值与错误：Toolbar item content。
实现流程：选择停止/开始采集按钮；再添加重新连接与设置按钮。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body#getter#var body: some ToolbarContent { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-onshowsettings-label#closure#closure()#callsite#Button { model.onShowSettings?() } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-reconnect-label#closure#closure()#callsite#Button { model.reconnect() } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-startcapture-label#closure#closure()#callsite#Button { model.startCapture() } label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-stopcapture-label#closure#closure()#callsite#Button { model.stopCapture() } label:</code>；框架动态调用：SwiftUI/AppKit 事件修饰器闭包；对应视图/用户事件发生时触发。
状态与副作用：仅构造界面。
并发及生命周期：SwiftUI toolbar 构建。
边界条件：capturePort 控制按钮分支。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-model-stopcapture-label-closure-sig1"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-stopcapture-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-stopcapture-label#closure#closure()#callsite#Button { model.stopCapture() } label:
完整签名：closure()；源码闭包类型：() -> Void；起止行：305–307；访问级别：private；所属类型/上下文：DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction。
功能与设计目的：结束当前采集。
输入参数：无；捕获 model。
返回值与错误：Void。
实现流程：调用 model.stopCapture。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction#closure#closure()#callsite#ToolbarItemGroup(placement: .primaryAction)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：触发设备采集停止回调。
并发及生命周期：用户点击时调用。
边界条件：capturePort 非 nil 时才构造该按钮。
算法及性能：O(1) 发起回调。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-closure-sig1"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button#closure#closure()#callsite#Button
完整签名：closure()；源码闭包类型：() -> some View；起止行：305–305；访问级别：private；所属类型/上下文：DashboardToolbar。
功能与设计目的：显示结束采集标签及红色强调。
输入参数：无。
返回值与错误：some View。
实现流程：Label “结束采集” 与 stop 图标；tint red。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：只在采集中使用。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-model-startcapture-label-closure-sig1"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-startcapture-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-startcapture-label#closure#closure()#callsite#Button { model.startCapture() } label:
完整签名：closure()；源码闭包类型：() -> Void；起止行：310–312；访问级别：private；所属类型/上下文：DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction。
功能与设计目的：开始单口采集。
输入参数：无；捕获 model。
返回值与错误：Void。
实现流程：调用 model.startCapture。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction#closure#closure()#callsite#ToolbarItemGroup(placement: .primaryAction)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：触发 onStartCapture(1)。
并发及生命周期：用户点击时调用。
边界条件：未连接时 Button disabled。
算法及性能：O(1) 发起回调。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-closure-sig2"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button#closure#closure()#callsite#Button#occurrence#2
完整签名：closure()；源码闭包类型：() -> some View；起止行：310–310；访问级别：private；所属类型/上下文：DashboardToolbar。
功能与设计目的：显示开始采集标签。
输入参数：无。
返回值与错误：some View。
实现流程：构造 record.circle 标签。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：只在 capturePort nil 时使用。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-model-reconnect-label-closure-sig1"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-reconnect-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-reconnect-label#closure#closure()#callsite#Button { model.reconnect() } label:
完整签名：closure()；源码闭包类型：() -> Void；起止行：315–317；访问级别：private；所属类型/上下文：DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction。
功能与设计目的：请求重新连接设备。
输入参数：无；捕获 model。
返回值与错误：Void。
实现流程：调用 model.reconnect。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction#closure#closure()#callsite#ToolbarItemGroup(placement: .primaryAction)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：触发 TrayController 重连回调。
并发及生命周期：用户点击时同步发起。
边界条件：未启用设备时禁用。
算法及性能：O(1) 发起回调。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-closure-sig3"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button#closure#closure()#callsite#Button#occurrence#3
完整签名：closure()；源码闭包类型：() -> some View；起止行：315–315；访问级别：private；所属类型/上下文：DashboardToolbar。
功能与设计目的：显示重新连接按钮内容和快捷键帮助。
输入参数：无。
返回值与错误：some View。
实现流程：Label arrow.clockwise；应用 help 与 ⌘R shortcut。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：内容固定。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-model-onshowsettings-label-closure-sig1"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-onshowsettings-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button-model-onshowsettings-label#closure#closure()#callsite#Button { model.onShowSettings?() } label:
完整签名：closure()；源码闭包类型：() -> Void；起止行：321–323；访问级别：private；所属类型/上下文：DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction。
功能与设计目的：打开设备设置。
输入参数：无；捕获 model。
返回值与错误：Void。
实现流程：调用可选 model.onShowSettings。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction#closure#closure()#callsite#ToolbarItemGroup(placement: .primaryAction)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：可能打开设置窗口。
并发及生命周期：用户点击时。
边界条件：回调为 nil 时无操作。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-button-closure-sig4"></a>
### <code>DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction.closure@button#closure#closure()#callsite#Button#occurrence#4
完整签名：closure()；源码闭包类型：() -> some View；起止行：321–321；访问级别：private；所属类型/上下文：DashboardToolbar。
功能与设计目的：显示设备设置齿轮图标及文字。
输入参数：无。
返回值与错误：some View。
实现流程：创建 Label。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 控件 action/label 闭包；交互或构建控件时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定标签。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardsidebarstatus-body-closure-vstack-alignment-leading-spacing-7-closure-sig1"></a>
### <code>DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)
完整签名：closure()；源码闭包类型：() -> some View；起止行：332–346；访问级别：private；所属类型/上下文：DashboardSidebarStatus.body。
功能与设计目的：父实现体为 DashboardSidebarStatus.body；组合连接状态、版本/接收状态及分隔线。
输入参数：无；捕获 model。
返回值与错误：some View。
实现流程：构建 HStack；显示 firmware.map 结果或连接 fallback；底部对齐并 overlay Divider。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7.closure@text-model-snapshot-firmware-map#closure#closure($0)#callsite#Text(model.snapshot.firmware.map</code>；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：只读 model。
并发及生命周期：SwiftUI 构建。
边界条件：无固件时按 connected 区分文案。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardsidebarstatus-body-closure-vstack-alignment-leading-spacing-7-closure-hstack-spacing-8-closure-sig1"></a>
### <code>DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7.closure@hstack-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7.closure@hstack-spacing-8#closure#closure()#callsite#HStack(spacing: 8)
完整签名：closure()；源码闭包类型：() -> some View；起止行：333–340；访问级别：private；所属类型/上下文：DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7。
功能与设计目的：显示连接灯和连接文案。
输入参数：无；捕获 model.snapshot.connected。
返回值与错误：some View。
实现流程：按 connected 选择 Theme.ok/secondary 与文案；加 Spacer。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：连接状态布尔值控制内容。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardsidebarstatus-body-closure-vstack-alignment-leading-spacing-7-closure-text-model-snapshot-firmware-map-closure-sig1"></a>
### <code>DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7.closure@text-model-snapshot-firmware-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7.closure@text-model-snapshot-firmware-map#closure#closure($0)#callsite#Text(model.snapshot.firmware.map
完整签名：closure($0)；源码闭包类型：(_ firmware: String) -> String；起止行：341–341；访问级别：private；所属类型/上下文：DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7。
功能与设计目的：父实现体为 DashboardSidebarStatus.body；语法位置为 snapshot.firmware.map；firmware 非 nil 时触发。
输入参数：固件版本字符串。
返回值与错误：带“固件”前缀的 String。
实现流程：插入 firmware 文本。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7#closure#closure()#callsite#VStack(alignment: .leading, spacing: 7)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合/序列闭包；所属操作同步执行时触发。
状态与副作用：无。
并发及生命周期：同步未逃逸。
边界条件：nil 时不调用并进入外层 fallback。
算法及性能：O(字符串长度)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

<a id="sym-dashboardview-dashboardsidebarstatus-body-closure-overlay-alignment-top-closure-sig1"></a>
### <code>DashboardSidebarStatus.body.closure@overlay-alignment-top</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body.closure@overlay-alignment-top#closure#closure()#callsite#.overlay(alignment: .top)
完整签名：closure()；源码闭包类型：() -> some View；起止行：350–350；访问级别：private；所属类型/上下文：DashboardSidebarStatus.body。
功能与设计目的：在状态区顶部绘制分隔线。
输入参数：无；无捕获。
返回值与错误：some View。
实现流程：返回 Divider。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardSidebarStatus.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器闭包；父视图求值时触发。
状态与副作用：无。
并发及生命周期：SwiftUI 构建。
边界条件：固定顶部 overlay。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

