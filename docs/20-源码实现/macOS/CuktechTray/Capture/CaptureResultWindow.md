# CaptureResultWindow.swift

源码版本：<code>5ce95d6</code>；源码路径：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift</code>。

## 视图、样本和窗口生命周期

<code>CaptureResultView</code> 以 result.id 作为 Equatable 相等依据。页头提供该单条记录全程能量 Wh、电量 mAh、平均/峰值功率 W 和总时长；曲线页调用 CaptureTraceView，读数页只列 stats.samples 中保留的样本。CaptureAccumulator.sampleCount 可能大于 samples.count：前者是整个采集过程的样本数，后者最多 7200 点；全程统计读累计字段，曲线/明细/CSV 只依赖保留点。

读数表对保留点按 outputFilter 先过滤再按 sortOrder 排序；初始按相对时间 t 升序。数值列时间、电压、电流、功率带 KeyPathComparator 值键，状态列没有 value 键。选中集合用 sample.id（t）保存。输出状态变化时清空选择。复制选中行按当前可见顺序生成制表符文本；⌘C 的 onCopyCommand 和“复制所选”按钮使用同一文本。复制摘要另取 Core 的 result.summaryText。

单记录 CSV 始终通过 NSSavePanel 选择位置，不使用表格筛选或排序结果；文件以 UTF-8 BOM 开头，正文来自 CaptureResult.csvText()，含表头与全部保留样本，数值格式固定、行尾 CRLF，写入使用 .atomic。保存面板取消不改状态；成功显示路径，写入失败显示 localizedDescription。Core 的 testCsvExport 有 CSV 文本断言；没有该保存面板或 NSWindow 的直接测试。

<code>CaptureResultController.shared</code> 持有最多一个报告 NSWindow。show 先关闭现有窗口，创建新窗口并将 CapturePortReportView 放入 FirstMouseHostingView，激活应用、居中和置前后保存引用。窗口关闭时，windowWillClose 仅在关闭对象仍是当前窗口时清空引用。show 的调用来源包括归档列表的 primaryAction 和采集完成回调；四口报告内“采样明细”以 sheet 展示 CaptureResultView。

电气均值按有效输出时长计算；有效输出秒只来自可积分且下一点 live 的区间。能量、输出电量、峰值、有效时长和 voltageChanges 来自 CaptureAccumulator 的累计字段；样本表、悬停曲线和 CSV 使用保留样本。mAh 为 A·s/3.6，不是电池侧容量换算。

## 类型与属性

| 类型/属性 | 声明及行为 |
|---|---|
| CaptureResultViewModel.copied | `@Published Bool`，摘要复制后设为 true，用于按钮文案；视图模型内存状态，不持久化 |
| CaptureResultViewModel.exportedPath | `@Published String?`，成功导出后保存路径供页脚显示；失败时清空 |
| CaptureResultViewModel.exportError | `@Published String?`，保存抛错后显示 `localizedDescription`；成功时清空 |
| CaptureResultView.result | 不可变 `CaptureResult`，来源为采集完成或归档读取 |
| CaptureResultView.onClose | 可选 `() -> Void` 回调；仅按钮存在时触发，不自行关闭窗口 |
| CaptureResultView.state | `@StateObject CaptureResultViewModel`，保存本视图的复制与单记录导出反馈 |
| CaptureResultView.showReadings | `@ViewState Bool`，初始 false，在曲线统计与读数表之间切换 |
| CaptureResultView.outputFilter | `@ViewState Int`，Picker 使用 0 全部、1 输出、2 空载/共用；过滤器读取 0、1，其余值落入第三类分支 |
| CaptureResultView.selectedSamples | `@ViewState Set<Double>`，存 `CaptureSample.id`；当前 id 是相对时间 `t`，同一时间值对应同一选中键 |
| CaptureResultView.sortOrder | `@ViewState [KeyPathComparator<CaptureSample>]`，初始按 `t` 升序，Table 标题可更新 |
| CaptureResultView.visibleSamples / selectedReadings / copiedReadings | 计算属性，分别执行过滤排序、选中行筛取、制表符文本生成；不持久化 |
| CaptureResultController.shared / window | 单例控制器持有至多一个报告 `NSWindow`；窗口关闭且仍为当前引用时清空 |

## 逐项实现记录

标识与字段定义见 [README](README.md)。行段为此源码文件的 1 起始行号；所有函数和访问器均为非抛出实现，exportCSV 在函数内部捕获写入错误。每条闭包均独列父 Symbol_ID、调用点语义和序号。

<a id="sym-captureresultwindow-captureresultview-lhs-rhs-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.==(lhs:rhs:)#method#static func == (lhs: Self, rhs: Self) -> Bool</code>
完整签名：<code>(lhs: CaptureResultView, rhs: CaptureResultView) -> Bool</code>；起止行：23-23；访问级别：internal
功能与设计目的：供 Equatable 比较采集结果身份
输入参数：lhs、rhs：待比较视图
返回值与错误：lhs.result.id == rhs.result.id
实现流程：错误：无 / 无抛出
调用关系：流程=读取 lhs 与 rhs 的 result.id 后比较
状态与副作用：直接调用者/被调者=SwiftUI Equatable 更新流程动态调用
并发及生命周期：读取 src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.id#accessor(get)#() -> String
边界条件：副作用=无
算法及性能：并发/生命周期=同步纯比较
需求及验证证据：需求 无持久状态；测试 适用边界=仅比较结果 id，不比较其他统计和显示状态；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-visiblesamples-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.visibleSamples#getter#private var visibleSamples: [CaptureSample] { get }</code>
完整签名：<code>() -> [CaptureSample]</code>；起止行：25-29；访问级别：private
功能与设计目的：生成当前筛选且按列排序的保留样本
输入参数：无
返回值与错误：排序后的 CaptureSample 数组
实现流程：错误：无 / 无抛出
调用关系：流程=先按 outputFilter 分类过滤 result.stats.samples，再按 sortOrder 排序
状态与副作用：直接调用者/被调者=CaptureResultView.body 的 sampleTable(compact:)
并发及生命周期：调用 filter 闭包并使用 KeyPathComparator
边界条件：副作用=分配过滤/排序数组，不改 result
算法及性能：并发/生命周期=视图计算时同步求值
需求及验证证据：需求 随筛选与排序状态更新；测试 适用边界=只遍历 result.stats.samples，即最多 7200 点；状态 复杂度/资源=O(n log n) 时间，O(n) 空间

<a id="sym-captureresultwindow-captureresultview-visiblesamples-closure-result-stats-samples-filter-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.visibleSamples.closure@result-stats-samples-filter#closure#closure($0)#callsite#result.stats.samples.filter</code>
完整签名：<code>(CaptureSample) -> Bool</code>；起止行：26-28；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.visibleSamples#accessor(get)#() -> [CaptureSample]</code>；语法位置/触发条件：result.stats.samples.filter.include[1]；捕获值：其他值接受非 live 或共享；输入输出及状态变化：参数 sample：候选 CaptureSample；返回 0 接受全部
功能与设计目的：按输出状态筛选单个样本
输入参数：sample：候选 CaptureSample
返回值与错误：0 接受全部
实现流程：1 接受 live 且非共享
调用关系：错误：无 / 无抛出 / filter 调用期间执行
状态与副作用：流程=读取 outputFilter 后组合 sample.live 与 sample.isSharedChannel
并发及生命周期：捕获=捕获 outputFilter
边界条件：sample 字段为输入
算法及性能：调用者/被调者=Swift 标准库 filter 回调
需求及验证证据：需求 父 getter 为 CaptureResultView.visibleSamples；测试 副作用=无；状态 并发/生命周期=每个样本一次同步调用

<a id="sym-captureresultwindow-captureresultview-selectedreadings-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.selectedReadings#getter#private var selectedReadings: [CaptureSample] { get }</code>
完整签名：<code>() -> [CaptureSample]</code>；起止行：31-33；访问级别：private
功能与设计目的：从当前可见样本中取已选行
输入参数：无
返回值与错误：按 visibleSamples 当前排序保留选择的行
实现流程：错误：无 / 无抛出
调用关系：流程=读取 visibleSamples，filter 检查每个 sample.id 是否在 selectedSamples
状态与副作用：直接调用者/被调者=CaptureResultView.copiedReadings、sampleTable(compact:)
并发及生命周期：调用 filter 闭包
边界条件：副作用=分配结果数组，不改选择集
算法及性能：并发/生命周期=读取当前视图的 selection 状态
需求及验证证据：需求 适用边界=仅复制可见行；测试 Set 键为 Double sample.id；状态 复杂度/资源=O(n) 时间，O(k) 空间

<a id="sym-captureresultwindow-captureresultview-selectedreadings-closure-visiblesamples-filter-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.selectedReadings.closure@visiblesamples-filter#closure#closure($0)#callsite#visibleSamples.filter</code>
完整签名：<code>(CaptureSample) -> Bool</code>；起止行：32-32；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.selectedReadings#accessor(get)#() -> [CaptureSample]</code>；语法位置/触发条件：visibleSamples.filter.selection[1]；捕获值：流程=查询选择 Set；输入输出及状态变化：参数 sample：当前可见 CaptureSample；返回 selectedSamples.contains(sample.id)
功能与设计目的：保留被选中的可见行
输入参数：sample：当前可见 CaptureSample
返回值与错误：selectedSamples.contains(sample.id)
实现流程：错误：无 / 无抛出 / selectedReadings 被访问时由 filter 调用
调用关系：捕获=捕获 selectedSamples
状态与副作用：sample.id 为输入
并发及生命周期：调用者/被调者=Swift 标准库 filter 回调
边界条件：父 getter 为 selectedReadings
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=getter 求值期间同步调用；测试 边界=选择 ID 与 CaptureSample.id 对应 t；状态 复杂度/资源=每项平均 O(1)，总 O(n)

<a id="sym-captureresultwindow-captureresultview-copiedreadings-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.copiedReadings#getter#private var copiedReadings: String { get }</code>
完整签名：<code>() -> String</code>；起止行：35-40；访问级别：private
功能与设计目的：生成复制所选行的制表符文本
输入参数：无
返回值与错误：表头加所选读数，列为时间、电压、电流、功率、状态
实现流程：错误：无 / 无抛出
调用关系：流程=创建表头→映射 selectedReadings→按制表符连接列→按换行符连接行
状态与副作用：直接调用者/被调者=footerActions 的复制摘要不调用此属性
并发及生命周期：sampleTable 的 onCopyCommand 与复制按钮调用
边界条件：调用 CaptureResultView.selectedReadings
算法及性能：副作用=仅分配字符串
需求及验证证据：需求 并发/生命周期=按复制动作同步求值；测试 不存储生成文本；状态 适用边界=仅当前筛选可见的选中读数

<a id="sym-captureresultwindow-captureresultview-copiedreadings-closure-s-t-v-t-a-t-w-t-selectedreadings-map-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.copiedReadings.closure@s-t-v-t-a-t-w-t-selectedreadings-map#closure#closure($0)#callsite#(["时间(s)\t电压(V)\t电流(A)\t功率(W)\t状态"] + selectedReadings.map {</code>
完整签名：<code>(CaptureSample) -> String</code>；起止行：36-39；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.copiedReadings#accessor(get)#() -> String</code>；语法位置/触发条件：selectedReadings.map.row[1]；捕获值：状态为共用/输出/空载；输入输出及状态变化：参数 sample：所选 CaptureSample；返回 返回五列字符串
功能与设计目的：格式化单行制表符读数
输入参数：sample：所选 CaptureSample
返回值与错误：返回五列字符串
实现流程：时间 1 位、电压 2 位、电流 3 位、功率 2 位
调用关系：错误：无 / 无抛出 / 复制文本生成时调用
状态与副作用：流程=按固定列序读取 t、voltage、current、power、状态
并发及生命周期：捕获=无显式外部捕获
边界条件：使用 sample 输入
算法及性能：调用者/被调者=Swift 标准库 map 回调
需求及验证证据：需求 父 getter 为 copiedReadings；测试 副作用=无；状态 并发/生命周期=复制时同步调用

<a id="sym-captureresultwindow-captureresultview-body-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body#getter#var body: some View { get }</code>
完整签名：<code>() -> some View</code>；起止行：42-71；访问级别：internal
功能与设计目的：按可用尺寸构造详情页并切换曲线统计与读数表
输入参数：无
返回值与错误：返回 View
实现流程：错误：无 / 无抛出
调用关系：流程=GeometryReader 得尺寸→按宽<600 或高<560 判 compact→header→按 showReadings 选表格或曲线加统计→footer
状态与副作用：直接调用者/被调者=SwiftUI View.body 动态读取
并发及生命周期：调用 CaptureResultView.header、sampleTable、electricalStatistics、footer 与 CaptureTraceView.init
边界条件：副作用=创建视图
算法及性能：不写结果数据
需求及验证证据：需求 并发/生命周期=SwiftUI 更新时求值；测试 @ViewState 决定子视图及选择状态；状态 适用边界=不包含完整归档汇总构建

<a id="sym-captureresultwindow-captureresultview-body-closure-geometryreader-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>
完整签名：<code>(GeometryProxy) -> ViewContent</code>；起止行：43-68；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：GeometryReader.content[1]；捕获值：流程=读取宽高，设置 compact 后返回 ScrollView；输入输出及状态变化：参数 geometry：GeometryProxy；返回 ViewContent
功能与设计目的：以布局尺寸选择 compact 视图
输入参数：geometry：GeometryProxy
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 布局尺寸提供时触发
调用关系：捕获=捕获父视图字段
状态与副作用：geometry 为输入
并发及生命周期：调用者/被调者=SwiftUI GeometryReader 动态回调
边界条件：父为 CaptureResultView.body
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=布局变化时同步重求；测试 边界=compact 条件为 width < 600 或 height < 560；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-body-closure-geometryreader-closure-scrollview-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body.closure@geometryreader.closure@scrollview#closure#closure()#callsite#ScrollView</code>
完整签名：<code>() -> ViewContent</code>；起止行：45-66；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：GeometryReader.ScrollView.content[1]；捕获值：流程=先构造 VStack 内容，设置基于内容的滚动回弹；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：构造可滚动详情
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / ScrollView 构建时触发
调用关系：捕获=捕获 compact、showReadings、result 及子视图状态
状态与副作用：调用者/被调者=SwiftUI ScrollView ViewBuilder
并发及生命周期：父为 CaptureResultView.body
边界条件：副作用=无
算法及性能：并发/生命周期=视图更新时同步求值
需求及验证证据：需求 边界=滚动区域只包当前详情内容；测试 复杂度/资源=固定结构成本；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-body-closure-geometryreader-closure-scrollview-closure-vstack-spacing-0-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body.closure@geometryreader.closure@scrollview.closure@vstack-spacing-0#closure#closure()#callsite#VStack(spacing: 0)</code>
完整签名：<code>() -> ViewContent</code>；起止行：46-63；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：GeometryReader.ScrollView.VStack.content[1]；捕获值：流程=header→Divider→表格或曲线/统计→Divider→footer；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：按顺序组合页头、详情主体与页脚
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建详情栈时触发
调用关系：捕获=捕获 self、compact、showReadings
状态与副作用：调用者/被调者=SwiftUI VStack ViewBuilder
并发及生命周期：直接调用 header、sampleTable、electricalStatistics、footer、CaptureTraceView.init
边界条件：副作用=无
算法及性能：并发/生命周期=视图更新时同步求值
需求及验证证据：需求 边界=showReadings 只在表格与曲线统计间切换；测试 复杂度/资源=O(1) 节点，样本工作由子方法承担；状态 需求=R-10、R-11

<a id="sym-captureresultwindow-captureresultview-body-closure-geometryreader-closure-scrollview-closure-vstack-spacing-0-closure-vstack-alignment-leading-spacing-18-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body.closure@geometryreader.closure@scrollview.closure@vstack-spacing-0.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)</code>
完整签名：<code>() -> ViewContent</code>；起止行：52-58；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：GeometryReader.ScrollView.VStack.detail.VStack.content[1]；捕获值：流程=构造 CaptureTraceView 并设置卡片背景/边框，再读取 electricalStatistics；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列单记录曲线与电气统计卡片
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建曲线/统计分支时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI VStack ViewBuilder
并发及生命周期：调用 CaptureTraceView.init 与 getter src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View
边界条件：副作用=无
算法及性能：并发/生命周期=曲线与统计分支显示时同步构建
需求及验证证据：需求 边界=仅 showReadings 为 false 时触发；测试 复杂度/资源=固定节点；状态 曲线成本由 CaptureTraceView.init 承担

<a id="sym-captureresultwindow-captureresultview-header-compact-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#method#private func header(compact: Bool) -> some View</code>
完整签名：<code>(compact: Bool) -> some View</code>；起止行：73-112；访问级别：private
功能与设计目的：构造记录标题、日期、结束原因、指标及内容切换器
输入参数：compact：是否采用紧凑间距
返回值与错误：返回 View
实现流程：错误：无 / 无抛出
调用关系：流程=按 result.portIndex 着色→格式化日期/原因→生成四个指标→Picker 切换曲线与读数→显示总时长
状态与副作用：直接调用者/被调者=CaptureResultView.body
并发及生命周期：调用 summaryMetric、reasonColor getter、CaptureResult 格式字段
边界条件：副作用=无
算法及性能：并发/生命周期=SwiftUI 更新时同步构建
需求及验证证据：需求 compact 由 body 尺寸计算；测试 适用边界=portIndex 假定为 1...4；状态 显示能量 Wh、电量 mAh、功率 W

<a id="sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20#closure#closure()#callsite#VStack(alignment: .leading, spacing: compact ? 12 : 20)</code>
完整签名：<code>() -> ViewContent</code>；起止行：74-109；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.content[1]；捕获值：流程=HStack 标题→LazyVGrid 指标→HStack 内容选项/时长；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列标题、指标区和内容选择器
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建 header 时触发
调用关系：捕获=捕获 result、compact、reasonColor
状态与副作用：调用者/被调者=SwiftUI VStack
并发及生命周期：调用 summaryMetric
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新同步构建
需求及验证证据：需求 边界=4 个指标为固定数量；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-hstack-alignment-top-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20.closure@hstack-alignment-top#closure#closure()#callsite#HStack(alignment: .top)</code>
完整签名：<code>() -> ViewContent</code>；起止行：75-92；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.title.HStack.content[1]；捕获值：流程=图标→端口名与时间→原因标签；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：显示端口、开始结束时间和停止原因
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建标题行时触发
调用关系：捕获=捕获 result、reasonColor
状态与副作用：调用者/被调者=SwiftUI HStack
并发及生命周期：读取 result 与 reasonColor
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新同步构建
需求及验证证据：需求 边界=开始/结束时间为绝对日期；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-hstack-alignment-top-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20.closure@hstack-alignment-top.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>
完整签名：<code>() -> ViewContent</code>；起止行：82-86；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.title.metadata.VStack.content[1]；捕获值：流程=读取 portName 与 startedAt/endedAt 并格式化；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列端口名和日期时间文本
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建元信息时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI VStack 动态内容
并发及生命周期：读取 CaptureResult 字段
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新同步构建
需求及验证证据：需求 边界=日期格式由 Calendar.isDate 决定是否省略结束日期；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-lazyvgrid-columns-griditem-adaptive-minimum-150-alignment-leading-alignment-leading-spacing-14-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20.closure@lazyvgrid-columns-griditem-adaptive-minimum-150-alignment-leading-alignment-leading-spacing-14#closure#closure()#callsite#LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), alignment: .leading)], alignment: .leading, spacing: 14)</code>
完整签名：<code>() -> GridContent</code>；起止行：93-98；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：LazyVGrid.content[1]；捕获值：流程=依次调用 summaryMetric 显示 Wh、mAh、W、W；输入输出及状态变化：参数 无；返回 GridContent
功能与设计目的：排列四个汇总指标
输入参数：无
返回值与错误：GridContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建网格内容时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI LazyVGrid
并发及生命周期：调用 CaptureResultView.summaryMetric
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新/格子进入视域时由 SwiftUI 评估
需求及验证证据：需求 边界=四个固定指标；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-hstack-alignment-center-spacing-12-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20.closure@hstack-alignment-center-spacing-12#closure#closure()#callsite#HStack(alignment: .center, spacing: 12)</code>
完整签名：<code>() -> ViewContent</code>；起止行：99-108；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.mode.HStack.content[1]；捕获值：流程=Picker→Spacer→totalDurationText；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：显示内容切换器及总时长
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建模式行时触发
调用关系：捕获=捕获 showReadings、result
状态与副作用：调用者/被调者=SwiftUI HStack
并发及生命周期：读取 CaptureResult.totalDurationText
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新同步构建
需求及验证证据：需求 边界=状态绑定到 showReadings；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-hstack-alignment-center-spacing-12-closure-picker-selection-showreadings-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20.closure@hstack-alignment-center-spacing-12.closure@picker-selection-showreadings#closure#closure()#callsite#Picker("记录内容", selection: $showReadings) {</code>
完整签名：<code>() -> PickerContent</code>；起止行：100-103；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.header(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.mode.HStack.Picker.content[1]；捕获值：错误：无 / 无抛出 / Picker 构建时创建选项；输入输出及状态变化：参数 无；返回 PickerContent
功能与设计目的：提供曲线统计与读数两个选项
输入参数：无
返回值与错误：PickerContent
实现流程：标签 false/true
调用关系：用户交互经绑定改变 state
状态与副作用：流程=构造两个 Label 并绑定 showReadings
并发及生命周期：捕获=捕获 showReadings
边界条件：调用者/被调者=SwiftUI Picker ViewBuilder
算法及性能：副作用=用户选择后改变 showReadings
需求及验证证据：需求 并发/生命周期=Picker 在 view 生命周期内绑定 @ViewState；测试 边界=只包含两个固定标签；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-summarymetric-value-unit-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.summaryMetric(_:value:unit:)#method#private func summaryMetric(_ title: String, value: String, unit: String) -> some View</code>
完整签名：<code>(title: String, value: String, unit: String) -> some View</code>；起止行：114-123；访问级别：private
功能与设计目的：构造单个标题、数值和单位指标
输入参数：title：指标名
返回值与错误：value：已格式化值
实现流程：unit：单位
调用关系：返回/错误=返回 View
状态与副作用：错误：无 / 无抛出
并发及生命周期：流程=VStack 显示标题→HStack 显示数值与单位
边界条件：直接调用者/被调者=header LazyVGrid content closure
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=每个网格项构建时同步调用；测试 适用边界=不自行计算指标；状态 格式由 CaptureResult getter 提供

<a id="sym-captureresultwindow-captureresultview-summarymetric-value-unit-closure-vstack-alignment-leading-spacing-6-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.summaryMetric(_:value:unit:).closure@vstack-alignment-leading-spacing-6#closure#closure()#callsite#VStack(alignment: .leading, spacing: 6)</code>
完整签名：<code>() -> ViewContent</code>；起止行：115-121；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.summaryMetric(title:value:unit:)#func#(title: String, value: String, unit: String) -> some View</code>；语法位置/触发条件：VStack.content[1]；捕获值：流程=Text(title)→HStack(value, unit)；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：垂直显示标题与数值行
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / summaryMetric 被 header 网格调用时触发
调用关系：捕获=捕获 title、value、unit
状态与副作用：调用者/被调者=SwiftUI VStack
并发及生命周期：调用本符号 HStack 闭包
边界条件：副作用=无
算法及性能：并发/生命周期=SwiftUI 构建每个指标项时调用
需求及验证证据：需求 边界=由调用者提供字符串；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-summarymetric-value-unit-closure-vstack-alignment-leading-spacing-6-closure-hstack-alignment-firsttextbaseline-spacing-4-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.summaryMetric(_:value:unit:).closure@vstack-alignment-leading-spacing-6.closure@hstack-alignment-firsttextbaseline-spacing-4#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 4)</code>
完整签名：<code>() -> ViewContent</code>；起止行：117-120；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.summaryMetric(title:value:unit:)#func#(title: String, value: String, unit: String) -> some View</code>；语法位置/触发条件：VStack.value.HStack.content[1]；捕获值：流程=Text(value)→Text(unit)；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：水平显示数值和单位
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 指标行被构建时触发
调用关系：捕获=捕获 value、unit
状态与副作用：调用者/被调者=SwiftUI HStack
并发及生命周期：副作用=无
边界条件：并发/生命周期=父 getter/函数构建时同步求值
算法及性能：边界=不做单位换算
需求及验证证据：需求 复杂度/资源=O(1)；测试 需求=R-11；状态 测试证据=无直接 UI 测试

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#method#private func sampleTable(compact: Bool) -> some View</code>
完整签名：<code>(compact: Bool) -> some View</code>；起止行：125-193；访问级别：private
功能与设计目的：构造状态筛选、排序选择表、复制行操作和样本计数
输入参数：compact：紧凑布局标志
返回值与错误：返回 View
实现流程：错误：无 / 无抛出
调用关系：流程=取 visibleSamples/所选行→遍历原样本计数输出数→筛选 Picker→Table 列→空态→复制命令/按钮
状态与副作用：输出筛选变化时清除选择
并发及生命周期：直接调用者/被调者=CaptureResultView.body
边界条件：调用 visibleSamples、selectedReadings 逻辑、sampleNumber、copiedReadings
算法及性能：副作用=构造选择绑定
需求及验证证据：需求 输出筛选改变时清空 selectedSamples；测试 复制按钮写系统剪贴板；状态 并发/生命周期=由 body 按 showReadings 调用

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-let-selected-samples-filter-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@let-selected-samples-filter#closure#closure($0)#callsite#let selected = samples.filter</code>
完整签名：<code>(CaptureSample) -> Bool</code>；起止行：127-127；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：samples.filter.selectedRows[1]；捕获值：流程=检查样本 id 是否在选择集中；输入输出及状态变化：参数 sample：可见 CaptureSample；返回 selectedSamples.contains(sample.id)
功能与设计目的：计算当前显示样本中的已选行
输入参数：sample：可见 CaptureSample
返回值与错误：selectedSamples.contains(sample.id)
实现流程：错误：无 / 无抛出 / sampleTable 构造期间调用
调用关系：捕获=捕获 selectedSamples
状态与副作用：sample 为输入
并发及生命周期：调用者/被调者=Swift 标准库 filter
边界条件：父为 CaptureResultView.sampleTable(compact:)
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=表格重绘同步调用；测试 边界=只计当前可见行；状态 复杂度/资源=平均 O(1) 每项，总 O(n)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-let-outputcount-result-stats-samples-reduce-into-0-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@let-outputcount-result-stats-samples-reduce-into-0#closure#closure(count, sample)#callsite#let outputCount = result.stats.samples.reduce(into: 0)</code>
完整签名：<code>(inout Int, CaptureSample) -> Void</code>；起止行：128-130；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：stats.samples.reduce(into:).countOutput[1]；捕获值：错误：无 / 无抛出 / reduce 遍历每个保留样本；输入输出及状态变化：参数 count：累加器；返回 sample：当前保留样本
功能与设计目的：统计输出过滤器的输出样本数
输入参数：count：累加器
返回值与错误：sample：当前保留样本
实现流程：返回/错误/状态=对 live 且非共享样本 count 加一
调用关系：流程=逐个检查 live 与 isSharedChannel
状态与副作用：捕获=读取 sample
并发及生命周期：更新局部 count
边界条件：调用者/被调者=Swift 标准库 reduce(into:)
算法及性能：父为 sampleTable
需求及验证证据：需求 副作用=只改闭包局部 count；测试 并发/生命周期=sampleTable 每次重建时同步遍历；状态 边界=输出数忽略共用计量

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0#closure#closure()#callsite#return VStack(spacing: 0)</code>
完整签名：<code>() -> ViewContent</code>；起止行：131-192；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.content[1]；捕获值：流程=筛选标题行→Table 与空态/命令→计数和复制按钮；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：组合样本筛选、Table 与底部复制栏
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建 sampleTable 时触发
调用关系：捕获=捕获 samples、selected、outputCount、compact
状态与副作用：调用者/被调者=SwiftUI VStack
并发及生命周期：调用 copiedReadings 与 sampleNumber 的后代闭包
边界条件：副作用=内含筛选状态绑定、复制副作用
算法及性能：并发/生命周期=视图刷新同步构建
需求及验证证据：需求 边界=compact 只控制水平/垂直留白与辅助文字；测试 复杂度/资源=O(1) 结构；状态 表格数据操作见函数主体

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-hstack-spacing-10-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@hstack-spacing-10#closure#closure()#callsite#HStack(spacing: 10)</code>
完整签名：<code>() -> ViewContent</code>；起止行：132-146；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.filterHeader.HStack.content[1]；捕获值：流程=标题与帮助文→Spacer→Picker；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列明细说明和输出状态筛选器
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建筛选栏时触发
调用关系：捕获=捕获 compact、outputCount、result、outputFilter
状态与副作用：调用者/被调者=SwiftUI HStack
并发及生命周期：副作用=无
边界条件：并发/生命周期=构建表格头时求值
算法及性能：边界=Picker 标签总数取全部 samples 和 outputCount
需求及验证证据：需求 复杂度/资源=O(1) 节点；测试 需求=R-11；状态 测试证据=无直接 UI 测试

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-hstack-spacing-10-closure-vstack-alignment-leading-spacing-3-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@hstack-spacing-10.closure@vstack-alignment-leading-spacing-3#closure#closure()#callsite#VStack(alignment: .leading, spacing: 3)</code>
完整签名：<code>() -> ViewContent</code>；起止行：133-139；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.filterHeader.title.VStack.content[1]；捕获值：流程=总是显示标题；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：显示明细标题及非紧凑提示
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 构建标题区触发
调用关系：compact 为 false 时增加排序/复制提示
状态与副作用：捕获=捕获 compact
并发及生命周期：调用者/被调者=SwiftUI VStack
边界条件：副作用=无
算法及性能：并发/生命周期=构建标题时求值
需求及验证证据：需求 边界=compact 仅隐藏说明文本；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-hstack-spacing-10-closure-picker-selection-outputfilter-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@hstack-spacing-10.closure@picker-selection-outputfilter#closure#closure()#callsite#Picker("输出状态", selection: $outputFilter) {</code>
完整签名：<code>() -> PickerContent</code>；起止行：141-145；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.filterHeader.Picker.content[1]；捕获值：流程=按总数和输出数生成三项 Text；输入输出及状态变化：参数 无；返回 PickerContent
功能与设计目的：提供全部、输出、空载/共用筛选项
输入参数：无
返回值与错误：PickerContent
实现流程：selection tags 为 0、1、2 / 无抛出 / Picker 渲染/选择触发
调用关系：捕获=捕获 result、outputCount、outputFilter
状态与副作用：调用者/被调者=SwiftUI Picker 动态内容
并发及生命周期：绑定 outputFilter
边界条件：副作用=用户选择会触发 onChange 清除所选行
算法及性能：并发/生命周期=Picker 与 ViewState 同生命周期
需求及验证证据：需求 边界=“空载/共用”计数为总保留数减去输出数；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder#closure#closure()#callsite#Table(samples, selection: $selectedSamples, sortOrder: $sortOrder)</code>
完整签名：<code>() -> TableColumns</code>；起止行：149-161；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：Table.columns[1]；捕获值：流程=时间、电压、电流、功率数值列→状态列；输入输出及状态变化：参数 无；返回 TableColumns
功能与设计目的：声明五列样本读数
输入参数：无
返回值与错误：TableColumns
实现流程：错误：无 / 无抛出 / SwiftUI Table 初始化时触发
调用关系：捕获=捕获 sampleNumber
状态与副作用：调用者/被调者=SwiftUI Table columns builder
并发及生命周期：调用四个 TableColumn cell closure
边界条件：副作用=无
算法及性能：并发/生命周期=Table 创建/列布局时动态求值
需求及验证证据：需求 边界=状态列无 value key path，数值列可排序；测试 复杂度/资源=O(1) 列定义；状态 逐行成本由 cell closures 承担

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-tablecolumn-s-value-t-sa-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder.closure@tablecolumn-s-value-t-sa#closure#closure($0)#callsite#TableColumn("时间 (s)", value: \.t) { sa</code>
完整签名：<code>(CaptureSample) -> CellContent</code>；起止行：150-150；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：TableColumn.time.cell[1]；捕获值：流程=读取 t 并委托格式函数；输入输出及状态变化：参数 sample：当前行；返回 调用 sampleNumber(t, digits: 1)
功能与设计目的：绘制时间单元格
输入参数：sample：当前行
返回值与错误：调用 sampleNumber(t, digits: 1)
实现流程：错误：无 / 无抛出 / Table 行渲染时触发
调用关系：捕获=无显式捕获
状态与副作用：参数 sample
并发及生命周期：调用者/被调者=SwiftUI Table 按行动态调用
边界条件：调用 CaptureResultView.sampleNumber(_:,digits:)
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=单元格需要显示时调用；测试 边界=t 为相对采集开始秒数；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-tablecolumn-v-value-voltage-sa-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder.closure@tablecolumn-v-value-voltage-sa#closure#closure($0)#callsite#TableColumn("电压 (V)", value: \.voltage) { sa</code>
完整签名：<code>(CaptureSample) -> CellContent</code>；起止行：151-151；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：TableColumn.voltage.cell[1]；捕获值：流程=读取 voltage 并格式化；输入输出及状态变化：参数 sample：当前行；返回 调用 sampleNumber(voltage, digits: 2)
功能与设计目的：绘制电压单元格
输入参数：sample：当前行
返回值与错误：调用 sampleNumber(voltage, digits: 2)
实现流程：错误：无 / 无抛出 / Table 行渲染时触发
调用关系：捕获=无显式捕获
状态与副作用：参数 sample
并发及生命周期：调用者/被调者=SwiftUI Table 回调
边界条件：调用 sampleNumber
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=单元格需要显示时调用；测试 边界=单位 V；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-tablecolumn-a-value-current-sa-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder.closure@tablecolumn-a-value-current-sa#closure#closure($0)#callsite#TableColumn("电流 (A)", value: \.current) { sa</code>
完整签名：<code>(CaptureSample) -> CellContent</code>；起止行：152-152；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：TableColumn.current.cell[1]；捕获值：流程=读取 current 并格式化；输入输出及状态变化：参数 sample：当前行；返回 调用 sampleNumber(current, digits: 3)
功能与设计目的：绘制电流单元格
输入参数：sample：当前行
返回值与错误：调用 sampleNumber(current, digits: 3)
实现流程：错误：无 / 无抛出 / Table 行渲染时触发
调用关系：捕获=无显式捕获
状态与副作用：参数 sample
并发及生命周期：调用者/被调者=SwiftUI Table 回调
边界条件：调用 sampleNumber
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=单元格需要显示时调用；测试 边界=单位 A；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-tablecolumn-w-value-power-sa-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder.closure@tablecolumn-w-value-power-sa#closure#closure($0)#callsite#TableColumn("功率 (W)", value: \.power) { sa</code>
完整签名：<code>(CaptureSample) -> CellContent</code>；起止行：153-153；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：TableColumn.power.cell[1]；捕获值：流程=读取 power 并设置中等字重；输入输出及状态变化：参数 sample：当前行；返回 调用 sampleNumber(power, digits: 2)
功能与设计目的：绘制功率单元格
输入参数：sample：当前行
返回值与错误：调用 sampleNumber(power, digits: 2)
实现流程：错误：无 / 无抛出 / Table 行渲染时触发
调用关系：捕获=无显式捕获
状态与副作用：参数 sample
并发及生命周期：调用者/被调者=SwiftUI Table 回调
边界条件：调用 sampleNumber
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=单元格需要显示时调用；测试 边界=单位 W；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-tablecolumn-sa-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder.closure@tablecolumn-sa#closure#closure(sample)#callsite#TableColumn("状态") { sa</code>
完整签名：<code>(CaptureSample) -> CellContent</code>；起止行：154-160；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：TableColumn.status.cell[1]；捕获值：流程=先看 isSharedChannel，否则看 live；输入输出及状态变化：参数 sample：当前行；返回 返回圆点和状态文字
功能与设计目的：绘制带载/空载/共用状态
输入参数：sample：当前行
返回值与错误：返回圆点和状态文字
实现流程：错误：无 / 无抛出 / Table 行渲染时触发
调用关系：捕获=无显式捕获
状态与副作用：参数 sample
并发及生命周期：调用者/被调者=SwiftUI Table cell 回调
边界条件：读取 CaptureSample 字段
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=单元格需要显示时调用；测试 边界=共用状态优先于 live 文案；状态 状态列不参与 value-keypath 排序

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-table-samples-selection-selectedsamples-sortorder-sortorder-closure-tablecolumn-sa-closure-hstack-spacing-6-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@table-samples-selection-selectedsamples-sortorder-sortorder.closure@tablecolumn-sa.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>
完整签名：<code>() -> ViewContent</code>；起止行：155-158；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：TableColumn.status.HStack.content[1]；捕获值：流程=按 live 且非共享设置绿色，否则灰色；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：横排圆点与状态文字
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / status cell 构建时触发
调用关系：生成状态文字
状态与副作用：捕获=捕获 TableColumn 状态闭包参数 sample
并发及生命周期：调用者/被调者=SwiftUI HStack builder
边界条件：父为 status.cell 闭包
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=单元格渲染期间同步求值；测试 边界=颜色条件与文字状态共用 sample；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-overlay-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@overlay#closure#closure()#callsite#.overlay</code>
完整签名：<code>() -> ViewContent</code>；起止行：168-173；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：Table.overlay.content[1]；捕获值：流程=检查 samples.isEmpty 后生成空提示；输入输出及状态变化：参数 无；返回 有样本时不显示覆盖
功能与设计目的：样本过滤结果为空时覆盖空状态说明
输入参数：无
返回值与错误：有样本时不显示覆盖
实现流程：空时返回 ContentUnavailableView / 无抛出 / overlay 内容重算时触发
调用关系：捕获=捕获 samples
状态与副作用：调用者/被调者=SwiftUI overlay 动态内容
并发及生命周期：父为 sampleTable
边界条件：副作用=无
算法及性能：并发/生命周期=Table 内容刷新时求值
需求及验证证据：需求 边界=基于筛选后的 samples，不改变筛选；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-oncopycommand-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@oncopycommand#closure#closure()#callsite#.onCopyCommand</code>
完整签名：<code>() -> [NSItemProvider]</code>；起止行：174-174；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：Table.onCopyCommand.perform[1]；捕获值：错误：无 / 无抛出 / 收到复制命令时触发；输入输出及状态变化：参数 无；返回 无选择返回空数组
功能与设计目的：响应系统复制命令
输入参数：无
返回值与错误：无选择返回空数组
实现流程：有选择返回 copiedReadings 的 NSString provider
调用关系：流程=检查 selected.isEmpty→构造 provider
状态与副作用：捕获=捕获 selected、copiedReadings
并发及生命周期：调用者/被调者=SwiftUI onCopyCommand 动态回调
边界条件：调用 copiedReadings
算法及性能：副作用=向系统提供复制文本
需求及验证证据：需求 不主动清空剪贴板；测试 并发/生命周期=⌘C/复制命令触发时同步执行；状态 边界=仅输出当前 selected 行

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-onchange-of-outputfilter-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@onchange-of-outputfilter#closure#closure()#callsite#.onChange(of: outputFilter)</code>
完整签名：<code>(Int, Int) -> Void</code>；起止行：175-175；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：Table.onChange.outputFilter[1]；捕获值：流程=调用 selectedSamples.removeAll()；输入输出及状态变化：参数 oldValue/newValue：筛选值；返回 无返回值
功能与设计目的：筛选变化时清除旧行选择
输入参数：oldValue/newValue：筛选值
返回值与错误：无返回值
实现流程：错误：无 / 无抛出 / outputFilter 改变时触发
调用关系：捕获=捕获 selectedSamples
状态与副作用：接收旧/新筛选值
并发及生命周期：调用者/被调者=SwiftUI onChange 动态回调
边界条件：副作用=修改 selectedSamples
算法及性能：并发/生命周期=outputFilter 绑定改变后同步执行
需求及验证证据：需求 边界=仅对筛选变化触发；测试 复杂度/资源=Set 清空 O(k)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：178-189；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.footer.HStack.content[1]；捕获值：流程=显示样本计数→条件显示所选数→复制所选按钮；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：显示已显示数量、所选行数和复制按钮
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 底部栏渲染或按钮交互时触发
调用关系：捕获=捕获 samples、result、selected、copiedReadings
状态与副作用：调用者/被调者=SwiftUI HStack builder
并发及生命周期：Button action 写 NSPasteboard
边界条件：副作用=点击复制按钮会替换系统剪贴板字符串
算法及性能：并发/生命周期=界面更新同步构建
需求及验证证据：需求 按钮动作响应用户输入；测试 边界=数量分母为所有保留样本；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-hstack-closure-button-systemimage-doc-on-doc-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0.closure@hstack.closure@button-systemimage-doc-on-doc#closure#closure()#callsite#Button("复制所选", systemImage: "doc.on.doc") {</code>
完整签名：<code>() -> Void</code>；起止行：182-185；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleTable(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.footer.Button.copySelected.action[1]；捕获值：流程=清空 NSPasteboard.general→写入 copiedReadings；输入输出及状态变化：参数 无；返回 无返回值
功能与设计目的：将已选行写入系统剪贴板
输入参数：无
返回值与错误：无返回值
实现流程：无抛出 / 无抛出 / 用户按下复制所选按钮时触发
调用关系：捕获=捕获 copiedReadings
状态与副作用：调用者/被调者=SwiftUI Button action
并发及生命周期：调用 NSPasteboard.general API 与 getter copiedReadings
边界条件：副作用=替换通用剪贴板文本
算法及性能：并发/生命周期=用户点击时同步执行
需求及验证证据：需求 边界=按钮 disabled 条件为 selected.isEmpty；测试 复杂度/资源=O(k) 文本生成；状态 暂存 O(k)

<a id="sym-captureresultwindow-captureresultview-samplenumber-digits-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.sampleNumber(_:digits:)#method#private func sampleNumber(_ value: Double, digits: Int) -> some View</code>
完整签名：<code>(_ value: Double, digits: Int) -> some View</code>；起止行：195-200；访问级别：private
功能与设计目的：将数值按指定位数格式化为右对齐文本
输入参数：value：Double 数值
返回值与错误：digits：小数位数
实现流程：返回/错误=返回单行 Text
调用关系：错误：无 / 无抛出
状态与副作用：流程=String(format:)→monospacedDigit→右对齐布局
并发及生命周期：直接调用者/被调者=四个 TableColumn cell closures
边界条件：副作用=无
算法及性能：并发/生命周期=表格单元格构建时同步调用
需求及验证证据：需求 适用边界=格式字符串依赖 digits；测试 不做单位换算；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#getter#private var electricalStatistics: some View { get }</code>
完整签名：<code>() -> some View</code>；起止行：202-242；访问级别：private
功能与设计目的：构造平均/峰值 V/A/W、有效时长、电压区间与换档次数
输入参数：无
返回值与错误：返回统计 View
实现流程：错误：无 / 无抛出
调用关系：流程=读取 CaptureResult 格式 getter 与累计字段→构造 Grid→构造三个摘要行
状态与副作用：直接调用者/被调者=CaptureResultView.body
并发及生命周期：调用 CaptureResult 字段 getter及 row(name:value:) 三次
边界条件：副作用=无
算法及性能：并发/生命周期=SwiftUI 更新时同步计算
需求及验证证据：需求 读 CaptureResult 不改状态；测试 适用边界=平均值以有效输出秒为分母；状态 累计统计覆盖全程

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16#closure#closure()#callsite#VStack(alignment: .leading, spacing: 16)</code>
完整签名：<code>() -> ViewContent</code>；起止行：203-238；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.content[1]；捕获值：流程=Text 标题→Grid→Divider→HStack 摘要→说明；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：组合统计标题、表格、时长行与口径说明
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 视图读取 electricalStatistics 时触发
调用关系：捕获=捕获 result 与 row
状态与副作用：调用者/被调者=SwiftUI VStack
并发及生命周期：调用 Grid/HStack builder 与 row
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新同步构建
需求及验证证据：需求 边界=统计数字来自 CaptureResult 的全程字段；测试 复杂度/资源=O(1) 结构；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-grid-horizontalspacing-24-verticalspacing-12-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16.closure@grid-horizontalspacing-24-verticalspacing-12#closure#closure()#callsite#Grid(horizontalSpacing: 24, verticalSpacing: 12)</code>
完整签名：<code>() -> GridContent</code>；起止行：205-229；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.Grid.content[1]；捕获值：流程=表头 GridRow→电压→电流→功率行；输入输出及状态变化：参数 无；返回 GridContent
功能与设计目的：排列指标、平均和峰值三列
输入参数：无
返回值与错误：GridContent
实现流程：错误：无 / 无抛出 / Grid 构建时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI Grid content builder
并发及生命周期：读取 result 的格式属性
边界条件：副作用=无
算法及性能：并发/生命周期=统计视图构建时同步求值
需求及验证证据：需求 边界=固定三类电气量；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-grid-horizontalspacing-24-verticalspacing-12-closure-gridrow-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16.closure@grid-horizontalspacing-24-verticalspacing-12.closure@gridrow#closure#closure()#callsite#GridRow</code>
完整签名：<code>() -> GridContent</code>；起止行：206-210；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：GridRow.header.content[1]；捕获值：无；输入输出及状态变化：参数 无；返回 GridContent / 无抛出 / Grid 构建行时触发
功能与设计目的：显示指标/平均/峰值表头
输入参数：无
返回值与错误：GridContent / 无抛出 / Grid 构建行时触发
实现流程：依次显示三列名
调用关系：SwiftUI GridRow ViewBuilder
状态与副作用：无
并发及生命周期：构建统计网格时同步执行
边界条件：固定文本
算法及性能：O(1)
需求及验证证据：需求 R-11；测试 无直接 UI 测试；状态 本次未运行

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-grid-horizontalspacing-24-verticalspacing-12-closure-gridrow-closure-sig2"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16.closure@grid-horizontalspacing-24-verticalspacing-12.closure@gridrow#closure#closure()#callsite#GridRow#occurrence#2</code>
完整签名：<code>() -> GridContent</code>；起止行：212-216；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：GridRow.voltage.content[1]；捕获值：流程=标签→平均→峰值；输入输出及状态变化：参数 无；返回 GridContent
功能与设计目的：显示平均与峰值电压
输入参数：无
返回值与错误：GridContent
实现流程：来自 averageVoltageText、peakVoltageText / 无抛出 / Grid 构建行时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI GridRow
并发及生命周期：读取 CaptureResult getter
边界条件：副作用=无
算法及性能：并发/生命周期=构建行时读取
需求及验证证据：需求 边界=平均/峰值 V 的格式由 Core getter 给出；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-grid-horizontalspacing-24-verticalspacing-12-closure-gridrow-closure-sig3"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16.closure@grid-horizontalspacing-24-verticalspacing-12.closure@gridrow#closure#closure()#callsite#GridRow#occurrence#3</code>
完整签名：<code>() -> GridContent</code>；起止行：218-222；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：GridRow.current.content[1]；捕获值：流程=标签→平均→峰值；输入输出及状态变化：参数 无；返回 GridContent
功能与设计目的：显示平均与峰值电流
输入参数：无
返回值与错误：GridContent
实现流程：来自 averageCurrentText、peakCurrentText / 无抛出 / Grid 构建行时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI GridRow
并发及生命周期：读取 CaptureResult getter
边界条件：副作用=无
算法及性能：并发/生命周期=构建行时读取
需求及验证证据：需求 边界=平均/峰值 A；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-grid-horizontalspacing-24-verticalspacing-12-closure-gridrow-closure-sig4"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16.closure@grid-horizontalspacing-24-verticalspacing-12.closure@gridrow#closure#closure()#callsite#GridRow#occurrence#4</code>
完整签名：<code>() -> GridContent</code>；起止行：224-228；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：GridRow.power.content[1]；捕获值：流程=标签→平均→峰值；输入输出及状态变化：参数 无；返回 GridContent
功能与设计目的：显示平均与峰值功率
输入参数：无
返回值与错误：GridContent
实现流程：来自 averageText、peakText / 无抛出 / Grid 构建行时触发
调用关系：捕获=捕获 result
状态与副作用：调用者/被调者=SwiftUI GridRow
并发及生命周期：读取 CaptureResult getter
边界条件：副作用=无
算法及性能：并发/生命周期=构建行时读取
需求及验证证据：需求 边界=平均 W 按有效输出时长；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-electricalstatistics-closure-vstack-alignment-leading-spacing-16-closure-hstack-spacing-24-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics.closure@vstack-alignment-leading-spacing-16.closure@hstack-spacing-24#closure#closure()#callsite#HStack(spacing: 24)</code>
完整签名：<code>() -> ViewContent</code>；起止行：231-235；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.electricalStatistics#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.summary.HStack.content[1]；捕获值：流程=连续调用 row 三次并读取 activeDurationText、voltageText、voltageChanges；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：显示有效输出时长、电压区间、换档数
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 统计卡片构建时触发
调用关系：捕获=捕获 result 与 row
状态与副作用：调用者/被调者=SwiftUI HStack builder
并发及生命周期：调用 CaptureResultView.row
边界条件：副作用=无
算法及性能：并发/生命周期=视图构建时同步求值
需求及验证证据：需求 边界=三项摘要固定；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-footer-compact-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:)#method#private func footer(compact: Bool) -> some View</code>
完整签名：<code>(compact: Bool) -> some View</code>；起止行：244-277；访问级别：private
功能与设计目的：显示截断提示、导出状态、设备副标题和操作按钮
输入参数：compact：紧凑布局标志
返回值与错误：返回 View
实现流程：错误：无 / 无抛出
调用关系：流程=样本数超过保留数时提示→导出成功路径/失败信息→ViewThatFits 选择横排或窄版
状态与副作用：直接调用者/被调者=CaptureResultView.body
并发及生命周期：调用 footerActions 与 subtitle getter
边界条件：副作用=无数据写入
算法及性能：并发/生命周期=随 view state 与结果更新
需求及验证证据：需求 导出结果保存在 StateObject；测试 适用边界=截断判断为 sampleCount > samples.count；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-footer-compact-closure-vstack-alignment-leading-spacing-8-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:).closure@vstack-alignment-leading-spacing-8#closure#closure()#callsite#VStack(alignment: .leading, spacing: 8)</code>
完整签名：<code>() -> ViewContent</code>；起止行：245-275；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.content[1]；捕获值：流程=三个条件提示→ViewThatFits 两种布局；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列截断提示、导出状态与自适应底栏
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / footer 构建时触发
调用关系：捕获=捕获 result、state、subtitle、footerActions
状态与副作用：调用者/被调者=SwiftUI VStack
并发及生命周期：调用 subtitle、footerActions
边界条件：副作用=无
算法及性能：并发/生命周期=视图刷新时求值
需求及验证证据：需求 边界=只有超上限或导出状态非空时显示附加消息；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-footer-compact-closure-vstack-alignment-leading-spacing-8-closure-viewthatfits-in-horizontal-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:).closure@vstack-alignment-leading-spacing-8.closure@viewthatfits-in-horizontal#closure#closure()#callsite#ViewThatFits(in: .horizontal)</code>
完整签名：<code>() -> ViewContent</code>；起止行：259-273；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：VStack.ViewThatFits.content[1]；捕获值：流程=先尝试标题/按钮同排，再尝试副标题与按钮分行；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：按水平空间选宽版或紧凑版底栏
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / SwiftUI 测量布局时触发
调用关系：捕获=捕获 subtitle、footerActions
状态与副作用：调用者/被调者=SwiftUI ViewThatFits 回调
并发及生命周期：调用 footerActions
边界条件：副作用=无
算法及性能：并发/生命周期=布局空间变化时由 SwiftUI 选择
需求及验证证据：需求 边界=两种布局共用同一操作集合；测试 复杂度/资源=固定节点；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-footer-compact-closure-vstack-alignment-leading-spacing-8-closure-viewthatfits-in-horizontal-closure-hstack-spacing-10-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:).closure@vstack-alignment-leading-spacing-8.closure@viewthatfits-in-horizontal.closure@hstack-spacing-10#closure#closure()#callsite#HStack(spacing: 10)</code>
完整签名：<code>() -> ViewContent</code>；起止行：260-264；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：ViewThatFits.wide.HStack.content[1]；捕获值：捕获 subtitle、footerActions；输入输出及状态变化：参数 无；返回 ViewContent / 无抛出 / ViewThatFits 评估候选布局时触发
功能与设计目的：构造宽布局副标题与操作区
输入参数：无
返回值与错误：ViewContent / 无抛出 / ViewThatFits 评估候选布局时触发
实现流程：Text(subtitle)→Spacer→footerActions
调用关系：SwiftUI HStack
状态与副作用：调用 subtitle 与 footerActions
并发及生命周期：副作用=无
边界条件：并发/生命周期=宽布局被选中时构建
算法及性能：边界=fixedSize 副标题
需求及验证证据：需求 复杂度/资源=O(1)；测试 需求=R-11；状态 测试证据=无直接 UI 测试

<a id="sym-captureresultwindow-captureresultview-footer-compact-closure-vstack-alignment-leading-spacing-8-closure-viewthatfits-in-horizontal-closure-vstack-alignment-leading-spacing-8-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:).closure@vstack-alignment-leading-spacing-8.closure@viewthatfits-in-horizontal.closure@vstack-alignment-leading-spacing-8#closure#closure()#callsite#VStack(alignment: .leading, spacing: 8)</code>
完整签名：<code>() -> ViewContent</code>；起止行：265-272；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：ViewThatFits.compact.VStack.content[1]；捕获值：捕获 subtitle、footerActions；输入输出及状态变化：参数 无；返回 ViewContent / 无抛出 / ViewThatFits 评估候选布局时触发
功能与设计目的：构造窄布局副标题及右对齐操作区
输入参数：无
返回值与错误：ViewContent / 无抛出 / ViewThatFits 评估候选布局时触发
实现流程：Text(subtitle)→HStack Spacer/footerActions
调用关系：SwiftUI VStack/HStack
状态与副作用：无
并发及生命周期：空间不足采用该分支
边界条件：副标题最多一行并截断
算法及性能：O(1)
需求及验证证据：需求 R-11；测试 无直接 UI 测试；状态 本次未运行

<a id="sym-captureresultwindow-captureresultview-footer-compact-closure-vstack-alignment-leading-spacing-8-closure-viewthatfits-in-horizontal-closure-vstack-alignment-leading-spacing-8-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:).closure@vstack-alignment-leading-spacing-8.closure@viewthatfits-in-horizontal.closure@vstack-alignment-leading-spacing-8.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：268-271；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footer(compact:)#func#(compact: Bool) -> some View</code>；语法位置/触发条件：ViewThatFits.compact.VStack.HStack.content[1]；捕获值：捕获 footerActions；输入输出及状态变化：参数 无；返回 ViewContent / 无抛出 / 紧凑布局被评估时触发
功能与设计目的：将操作按钮靠右排列
输入参数：无
返回值与错误：ViewContent / 无抛出 / 紧凑布局被评估时触发
实现流程：Spacer→footerActions
调用关系：SwiftUI HStack
状态与副作用：调用 footerActions
并发及生命周期：副作用=无
边界条件：并发/生命周期=窄布局构建时同步执行
算法及性能：边界=固定两个子项
需求及验证证据：需求 复杂度/资源=O(1)；测试 需求=R-11；状态 测试证据=无直接 UI 测试

<a id="sym-captureresultwindow-captureresultview-footeractions-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions#getter#private var footerActions: some View { get }</code>
完整签名：<code>() -> some View</code>；起止行：279-295；访问级别：private
功能与设计目的：提供复制摘要、导出 CSV 与可选完成按钮
输入参数：无
返回值与错误：返回 View
实现流程：错误：无 / 无抛出
调用关系：流程=容器内依次显示复制摘要、导出、存在 onClose 时显示完成
状态与副作用：直接调用者/被调者=footer 的宽/窄布局闭包
并发及生命周期：调用 result.summaryText、exportCSV
边界条件：副作用=复制动作改剪贴板和 state.copied
算法及性能：导出动作写文件或更新错误状态
需求及验证证据：需求 完成动作调用 onClose；测试 并发/生命周期=操作按钮在详情视图生命周期内；状态 事件按用户操作触发

<a id="sym-captureresultwindow-captureresultview-footeractions-closure-glasseffectcontainer-spacing-10-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions.closure@glasseffectcontainer-spacing-10#closure#closure()#callsite#GlassEffectContainer(spacing: 10)</code>
完整签名：<code>() -> ViewContent</code>；起止行：280-293；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions#accessor(get)#() -> some View</code>；语法位置/触发条件：GlassEffectContainer.content[1]；捕获值：流程=构造 HStack 按钮组；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：承载操作按钮的玻璃效果容器
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 容器构建时触发
调用关系：捕获=捕获 state、result、onClose、exportCSV
状态与副作用：调用者/被调者=SwiftUI GlassEffectContainer 动态内容
并发及生命周期：副作用=子操作会触发剪贴板/导出/关闭副作用
边界条件：并发/生命周期=SwiftUI 构建时同步求值
算法及性能：边界=无独立动作
需求及验证证据：需求 容器只包裹按钮；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-footeractions-closure-glasseffectcontainer-spacing-10-closure-hstack-spacing-10-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions.closure@glasseffectcontainer-spacing-10.closure@hstack-spacing-10#closure#closure()#callsite#HStack(spacing: 10)</code>
完整签名：<code>() -> ViewContent</code>；起止行：281-292；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions#accessor(get)#() -> some View</code>；语法位置/触发条件：GlassEffectContainer.HStack.content[1]；捕获值：流程=按源码顺序创建三个条件按钮；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列复制摘要、CSV 和可选完成按钮
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / 容器构建及用户点击时触发
调用关系：捕获=捕获 state、result、exportCSV、onClose
状态与副作用：调用者/被调者=SwiftUI HStack
并发及生命周期：Button action closures 回调
边界条件：副作用=点击后产生对应副作用
算法及性能：并发/生命周期=视图更新同步构建
需求及验证证据：需求 点击时触发事件；测试 边界=完成按钮仅在 onClose 非空时出现；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-footeractions-closure-glasseffectcontainer-spacing-10-closure-hstack-spacing-10-closure-button-state-copied-systemimage-doc-on-doc-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions.closure@glasseffectcontainer-spacing-10.closure@hstack-spacing-10.closure@button-state-copied-systemimage-doc-on-doc#closure#closure()#callsite#Button(state.copied ? "已复制" : "复制摘要", systemImage: "doc.on.doc") {</code>
完整签名：<code>() -> Void</code>；起止行：282-287；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions#accessor(get)#() -> some View</code>；语法位置/触发条件：HStack.Button.copySummary.action[1]；捕获值：流程=清空 NSPasteboard→写 result.summaryText→设置 copied=true；输入输出及状态变化：参数 无；返回 无返回值
功能与设计目的：复制 Core 提供的摘要文本
输入参数：无
返回值与错误：无返回值
实现流程：无抛出 / 无抛出 / 用户点击“复制摘要”时触发
调用关系：捕获=捕获 state、result
状态与副作用：调用者/被调者=SwiftUI Button 动态 action
并发及生命周期：调用 CaptureResult.summaryText getter
边界条件：副作用=覆盖系统剪贴板并更新 state.copied
算法及性能：并发/生命周期=用户点击时同步执行
需求及验证证据：需求 状态随 StateObject 生命周期；测试 边界=仅复制摘要，不读取表格所选行；状态 复杂度/资源=O(s) 摘要文本长度

<a id="sym-captureresultwindow-captureresultview-footeractions-closure-glasseffectcontainer-spacing-10-closure-hstack-spacing-10-closure-button-csv-systemimage-square-and-arrow-up-ex-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions.closure@glasseffectcontainer-spacing-10.closure@hstack-spacing-10.closure@button-csv-systemimage-square-and-arrow-up-ex#closure#closure()#callsite#Button("导出 CSV", systemImage: "square.and.arrow.up") { ex</code>
完整签名：<code>() -> Void</code>；起止行：288-288；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.footerActions#accessor(get)#() -> some View</code>；语法位置/触发条件：HStack.Button.exportCSV.action[1]；捕获值：流程=调用 CaptureResultView.exportCSV；输入输出及状态变化：参数 无；返回 无返回值
功能与设计目的：从按钮启动 CSV 保存流程
输入参数：无
返回值与错误：无返回值
实现流程：无抛出 / 无抛出 / 点击导出 CSV 时触发
调用关系：捕获=捕获 self/exportCSV
状态与副作用：调用者/被调者=SwiftUI Button action
并发及生命周期：调用 exportCSV
边界条件：副作用=导出成功/失败状态由被调函数更新
算法及性能：并发/生命周期=用户点击时同步启动 NSSavePanel
需求及验证证据：需求 边界=保存面板取消则无写入；测试 复杂度/资源=成本由 exportCSV 决定；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-exportcsv-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.exportCSV()#method#private func exportCSV()</code>
完整签名：<code>() -> Void</code>；起止行：299-318；访问级别：private
功能与设计目的：将当前记录保留样本写入用户选定 CSV 文件
输入参数：无
返回值与错误：成功时写 exportedPath 并清空 exportError
实现流程：取消无变化
调用关系：写入错误清 exportedPath 并保存 localizedDescription
状态与副作用：函数不抛出 / 无抛出
并发及生命周期：流程=配置 NSSavePanel→runModal/读取 url→BOM 加 result.csvText UTF-8→原子写入→更新状态
边界条件：catch 更新错误
算法及性能：直接调用者/被调者=footerActions 的 export 按钮 closure
需求及验证证据：需求 调用 src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.csvText#func#() -> String；测试 副作用=弹出系统保存面板，写文件，更新 state；状态 并发/生命周期=runModal 同步等待用户

<a id="sym-captureresultwindow-captureresultview-reasoncolor-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.reasonColor#getter#private var reasonColor: Color { get }</code>
完整签名：<code>() -> Color</code>；起止行：320-326；访问级别：private
功能与设计目的：按 CaptureEndReason 选择原因徽标颜色
输入参数：无
返回值与错误：disconnected→Theme.bad
实现流程：noData→琥珀色
调用关系：noLoad/stopped→Theme.dim
状态与副作用：错误：无 / 无抛出
并发及生命周期：流程=switch result.reason
边界条件：直接调用者/被调者=CaptureResultView.header 的 HStack.title 内容闭包
算法及性能：副作用=无
需求及验证证据：需求 并发/生命周期=按访问即时求值；测试 适用边界=覆盖四个 CaptureEndReason case；状态 复杂度/资源=O(1)

<a id="sym-captureresultwindow-captureresultview-subtitle-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.subtitle#getter#private var subtitle: String { get }</code>
完整签名：<code>() -> String</code>；起止行：328-332；访问级别：private
功能与设计目的：组合设备标签与非空固件版本
输入参数：无
返回值与错误：deviceLabel，可选附加 firmware
实现流程：错误：无 / 无抛出
调用关系：流程=初始化 parts→固件存在且非空时追加→以“ · ”连接
状态与副作用：直接调用者/被调者=CaptureResultView.footer 的宽/窄 ViewThatFits 闭包
并发及生命周期：副作用=局部数组与字符串分配
边界条件：并发/生命周期=布局刷新时计算
算法及性能：适用边界=firmware nil/空时不追加
需求及验证证据：需求 复杂度/资源=O(f) 时间和输出空间，f 为固件字符串长度；测试 需求=R-11；状态 测试证据=无直接 UI 测试

<a id="sym-captureresultwindow-captureresultview-row-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.row(_:_:)#method#private func row(_ name: String, _ value: String) -> some View</code>
完整签名：<code>(_ name: String, _ value: String) -> some View</code>；起止行：334-344；访问级别：private
功能与设计目的：构造一个统计标签与数值行
输入参数：name：行标签
返回值与错误：value：已格式化数值
实现流程：返回/错误=View
调用关系：错误：无 / 无抛出
状态与副作用：流程=HStack 显示 name、Spacer、value
并发及生命周期：直接调用者/被调者=electricalStatistics 的 summary HStack builder 三处调用
边界条件：副作用=无
算法及性能：并发/生命周期=统计卡片构建时同步调用
需求及验证证据：需求 适用边界=不格式化或转换 value；测试 复杂度/资源=O(1)；状态 需求=R-11

<a id="sym-captureresultwindow-captureresultview-row-closure-hstack-alignment-firsttextbaseline-spacing-8-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.row(_:_:).closure@hstack-alignment-firsttextbaseline-spacing-8#closure#closure()#callsite#HStack(alignment: .firstTextBaseline, spacing: 8)</code>
完整签名：<code>() -> ViewContent</code>；起止行：335-343；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.row(_:_:)#func#(_ name: String, _ value: String) -> some View</code>；语法位置/触发条件：HStack.content[1]；捕获值：流程=Text(name)→Spacer→Text(value)；输入输出及状态变化：参数 无；返回 ViewContent
功能与设计目的：排列标签与右侧数值
输入参数：无
返回值与错误：ViewContent
实现流程：错误：无 / 无抛出 / CaptureResultView.row 被调用时触发
调用关系：捕获=捕获 name、value
状态与副作用：调用者/被调者=SwiftUI HStack ViewBuilder
并发及生命周期：副作用=无
边界条件：并发/生命周期=row 调用时同步求值
算法及性能：边界=显示样式由 Theme 提供
需求及验证证据：需求 复杂度/资源=O(1)；测试 需求=R-11；状态 测试证据=无直接 UI 测试

<a id="sym-captureresultwindow-captureresultcontroller-show-records-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultController.show(_:records:)#method#func show(_ result: CaptureResult, records: [CaptureResult])</code>
完整签名：<code>(_ result: CaptureResult, records: [CaptureResult]) -> Void</code>；起止行：355-382；访问级别：internal
功能与设计目的：创建并展示单例持有的四口报告窗口
输入参数：result：聚焦记录
返回值与错误：records：同次采集记录
实现流程：返回/错误=无返回值
调用关系：无抛出 / 无抛出
状态与副作用：流程=先关闭旧 window→创建 860×740 NSWindow→配置标题/样式/行为→嵌入 FirstMouseHostingView(CapturePortReportView)→居中/激活/置前→保存引用
并发及生命周期：直接调用者/被调者=DashboardView.dashboardSidebar 的 primaryAction 闭包
边界条件：TrayController.startCapture(_:) 的 CaptureSession.onFinish 回调
算法及性能：调用 CapturePortReportView.init
需求及验证证据：需求 副作用=关闭已有窗口、创建窗口、激活 App、保存窗口引用；测试 并发/生命周期=AppKit 窗口操作由 UI/主线程调用点发起；状态 本方法无显式 actor 注解

<a id="sym-captureresultwindow-captureresultcontroller-windowwillclose-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultController.windowWillClose(_:)#method#func windowWillClose(_ notification: Notification)</code>
完整签名：<code>(_ notification: Notification) -> Void</code>；起止行：384-387；访问级别：internal
功能与设计目的：清理已关闭窗口引用
输入参数：notification：NSWindowDelegate 通知
返回值与错误：无返回值
实现流程：无抛出 / 无抛出
调用关系：流程=取通知 object 为 NSWindow 且与 window 身份相同才置 nil
状态与副作用：直接调用者/被调者=AppKit NSWindowDelegate 动态回调
并发及生命周期：由 show 设置 win.delegate=self
边界条件：副作用=更新 window 引用
算法及性能：并发/生命周期=窗口关闭生命周期回调
需求及验证证据：需求 同步执行；测试 适用边界=仅清理当前持有的同一窗口，其他通知无操作；状态 复杂度/资源=O(1)
