# CaptureTraceView.swift

源码版本：<code>5ce95d6</code>；源码路径：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift</code>。

## 数据与报告语义

本文件含单口 CaptureTraceView、四口 CapturePortReportView，以及私有指标和缺测区间类型。单口 init 读取 CaptureAccumulator.samples 与 cumulativeOutput()；二者均只覆盖保留数组。曲线横轴是 CaptureSample.t（相对首样本的秒数），悬停取最近真实样本；相邻样本间隔超过 1.5 秒时画灰带并断段，积分返回 nil 的区间也增加 segment。空载点保留，实测空载区间计入 observedSeconds，但不增加输出 Wh、mAh 与 effectiveSeconds。

四口报告的 window 为 selectedRecord.startedAt...endedAt。CaptureReportPort.build 按设备地址、端口与时间重叠挑选记录，所选记录优先，其他记录排序并去重重叠时段；积分区间裁切到报告时窗，缺测分段，累计值在报告点间携带。完整单记录落入完整查询区间时 totals 可用 CaptureAccumulator 全程累计字段；局部范围以保留样本重算。样本截断后的区间显示未保留时长，不从曲线样本反推统计。详情表和单记录 CSV 同样只含保留样本。

单位：W 功率、V 电压、A 电流、Wh 输出能量、mAh 输出电量；mAh 按 A·s/3.6 换算，不表示电池侧容量。完整全程累计数值与最多 7200 个保留样本属于不同统计范围。

## 类型与属性

| 类型/属性 | 声明及行为 |
|---|---|
| CaptureMetric | 私有 `String, CaseIterable` 枚举，顺序为功率、电压、电流、Wh、mAh；`unit`、`digits`、`index` 分别给单位、小数位和 `axes` 下标，`value(_:)` 只读取瞬时功率/电压/电流，累计项返回 -1 哨兵 |
| TraceGap.start / end | 相邻样本间隔超过 `CaptureAccumulator.maximumSampleGap` 时记录的相对秒边界；`id` 取 start 供 Charts `ForEach` 识别 |
| CaptureTraceView.accumulator / samples / port | 输入累计器、构造时复制出的保留样本数组、0 起始端口索引；初始化器未校验 port，调用者须传 0...3 |
| CaptureTraceView.metric / selectedTime / selectedRange / rangeStatistics | `@ViewState` 本地状态；指标初始功率，悬停时间和区间可空，选区统计在范围变化时更新 |
| CaptureTraceView.fullStatistics / cumulative / segments / gaps / axes | 初始化时从累计器与保留样本生成的只读快照；累计序列与 samples 同索引，segments 标识折线连续段，axes 固定五项 |
| CaptureTraceView.samplesAreOrdered / maximumSampleTime | 初始化计算；乱序样本关闭最近点二分查询路径，最大样本时间控制横轴右界 |
| CaptureTraceView.color / upperBound / selectedIndex / selectedStatistics | 计算属性：端口色、当前轴上界、最近样本索引、选区或全段统计；各自有独立实现体说明 |
| CapturePortReportView.selectedRecord / records / window | 当前记录、同一报告相关记录、以当前记录开始/结束时间构成的绝对日期范围 |
| CapturePortReportView.retainedWindow / ports / hasTruncatedSamples | 初始化派生值：由各记录保留样本确定图表范围、构造四个端口报告、标示任一记录是否已截断 |
| CapturePortReportView.exportDirectory | 可选导出目录；非 nil 时创建目录并写入该处，为 nil 时使用 NSSavePanel |
| CapturePortReportView.metric / selectedRange / sampleRecord / exportedPath / exportError | `@ViewState`：报告指标、选区、明细 sheet 记录、导出路径和导出错误，均为窗口内状态 |
| CapturePortReportView.reportRange / axis | 计算属性：把所选区间裁切到完整报告时间窗；由四口当前指标 maxima 生成共享纵轴 |

## 逐项实现记录

每项以锚点开头，下一行给出 Symbol_ID；随后按固定字段写用途、输入输出/错误、调用关系、副作用、并发/生命周期、边界、算法及需求/测试状态。闭包另外列父实现体、语法位置、触发、捕获和状态变化。测试引用为现有源码证据，本次未运行测试。

<a id="sym-capturetraceview-capturemetric-unit-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureMetric.unit#getter#var unit: String { get }</code>
完整签名：<code>() -> String</code>；起止行：9-11；访问级别：private
功能与设计目的：返回当前指标的纵轴单位
输入参数：无
返回值与错误：功率 W、电压 V、电流 A、能量 Wh、电量 mAh；无错误；无抛出
实现流程：按指标 case 映射单位
调用关系：调用方为单口 Chart y-axis builder；报告视图使用 CaptureReportMetric 对应映射
状态与副作用：无
并发及生命周期：按访问即时计算
边界条件：仅五种枚举值
算法及性能：O(1)
需求及验证证据：R-10；无直接 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturemetric-value-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureMetric.value(_:)#method#func value(_ sample: CaptureSample) -> Double</code>
完整签名：<code>(_ sample: CaptureSample) -> Double</code>；起止行：12-17；访问级别：private
功能与设计目的：读取瞬时功率、电压或电流曲线值
输入参数：sample：一个 CaptureSample
返回值与错误：瞬时指标值；Wh/mAh 返回 -1 哨兵；无错误；无抛出
实现流程：按当前指标取 sample.power/voltage/current；累计项不从样本字段取
调用关系：被调者为 CaptureTraceView.value(at:)
状态与副作用：无
并发及生命周期：同步纯函数
边界条件：只适用于瞬时指标
算法及性能：O(1)
需求及验证证据：R-10；无直接映射测试；验证未运行。

<a id="sym-capturetraceview-capturemetric-digits-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureMetric.digits#getter#var digits: Int { get }</code>
完整签名：<code>() -> Int</code>；起止行：18-18；访问级别：private
功能与设计目的：选取悬停读数小数位数
输入参数：无
返回值与错误：电流/电量为 3，其余为 2；无错误；无抛出
实现流程：判断 metric 是 current 或 charge
调用关系：由 CaptureTraceView.body 的 tooltip/bottom readout 读取
状态与副作用：无
并发及生命周期：按访问即时计算
边界条件：只影响格式
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturemetric-index-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureMetric.index#getter#var index: Int { get }</code>
完整签名：<code>() -> Int</code>；起止行：19-19；访问级别：private
功能与设计目的：映射指标到 axes 数组下标
输入参数：无
返回值与错误：返回 0...4 固定下标；无抛出
实现流程：switch 按 case 返回下标
调用关系：被 color/axis 计算及 Trace body 直接使用
状态与副作用：无
并发及生命周期：同步读取
边界条件：与五个指标数组顺序一致
算法及性能：O(1)
需求及验证证据：R-10；无直接测试；验证未运行。

<a id="sym-capturetraceview-tracegap-id-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#TraceGap.id#getter#var id: Double { get }</code>
完整签名：<code>() -> Double</code>；起止行：25-25；访问级别：private
功能与设计目的：以缺测开始时间作为图表识别标识
输入参数：无
返回值与错误：返回 start；无错误；无抛出
实现流程：读取 start
调用关系：Charts ForEach(gaps) 动态读取
状态与副作用：无
并发及生命周期：按访问读取
边界条件：同一 gaps 中 start 应唯一
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-init-accumulator-port-initializer-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.init(accumulator:port:)#initializer#init(accumulator: CaptureAccumulator, port: Int)</code>
完整签名：<code>(accumulator: CaptureAccumulator, port: Int) -> Void</code>；起止行：44-83；访问级别：internal
功能与设计目的：从保留样本建立单口曲线、缺测带、分段、坐标轴和全段保留样本统计
输入参数：accumulator：端口累计器；port：0 起始端口索引
返回值与错误：初始化 samples/cumulative/segments/gaps/axes/order/time/fullStatistics；无错误；无抛出
实现流程：取 samples→cumulativeOutput→顺序遍历时间、间隔、共享标记、积分有效性与 maxima→建 PowerAxis→statistics()
调用关系：调用方 src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body#accessor(get)#() -> some View 和 src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultView.body#accessor(get)#() -> some View；被调者 src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.cumulativeOutput()#func#() -> [CaptureOutputPoint]、src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.statistics(in:)#func#(in range: ClosedRange<Double>?) -> CaptureStatistics、PowerAxis.init
状态与副作用：分配多个按样本数增长的数组；不改 accumulator
并发及生命周期：同步初始化，结果随 View 值生命周期
边界条件：port 需 0...3；仅检查 retained samples；乱序时最近点搜索改线性
算法及性能：O(n) 时间和 O(n) 空间；n≤7200
需求及验证证据：R-10；testGapIsSkipped、testSharedChannelOwnerAndPassengerSamplesAreIdentified、testSampleCap（仅 Core 行为；未运行）；验证未运行。

<a id="sym-capturetraceview-capturetraceview-init-accumulator-port-closure-axes-maxima-map-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.init(accumulator:port:).closure@axes-maxima-map#closure#closure($0)#callsite#axes = maxima.map</code>
完整签名：<code>(Double) -> PowerAxis</code>；起止行：79-79；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.init(accumulator:port:)#init#(accumulator: CaptureAccumulator, port: Int) -> Void</code>；语法位置/触发条件：maxima.map.powerAxis[1]；捕获值：分配五个坐标轴；输入输出及状态变化：maximum：一个指标最大值；结果 PowerAxis；无错误；状态 init 求值时执行
功能与设计目的：为五项最大值构造坐标轴
输入参数：maximum：一个指标最大值
返回值与错误：PowerAxis；无错误；无抛出
实现流程：逐项调用 PowerAxis.init(maximum:)
调用关系：Swift 标准库 map；被调者 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#init#(maximum: Double) -> Void
状态与副作用：同步初始化
并发及生命周期：输入固定五项
边界条件：O(5) 时间/空间
算法及性能：R-10
需求及验证证据：无 UI 测试；不显式捕获；maximum 为输入；验证未运行。

<a id="sym-capturetraceview-capturetraceview-color-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.color#getter#private var color: Color { get }</code>
完整签名：<code>() -> Color</code>；起止行：85-85；访问级别：private
功能与设计目的：读取当前端口颜色
输入参数：无
返回值与错误：Theme.portColors[port]；无错误；无抛出
实现流程：按 port 下标读取颜色数组
调用关系：CaptureTraceView.body 及其 SwiftUI/Charts builder
状态与副作用：无
并发及生命周期：按需同步读取
边界条件：port 必须为 0...3
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-upperbound-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.upperBound#getter#private var upperBound: Double { get }</code>
完整签名：<code>() -> Double</code>；起止行：86-86；访问级别：private
功能与设计目的：读取当前指标 y 轴上界
输入参数：无
返回值与错误：axes[metric.index].upper；无错误；无抛出
实现流程：通过 metric.index 查轴上界
调用关系：CaptureTraceView.body Chart modifiers
状态与副作用：无
并发及生命周期：视图重算时读取
边界条件：下标须在 0...4
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-selectedindex-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.selectedIndex#getter#private var selectedIndex: Int? { get }</code>
完整签名：<code>() -> Int?</code>；起止行：87-89；访问级别：private
功能与设计目的：以悬停秒数定位最近样本
输入参数：无
返回值与错误：样本索引或 nil；无错误；无抛出
实现流程：selectedTime 非 nil 时调用 nearestSampleIndex
调用关系：body 的 tooltip 和底部状态；调用 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex(_:to:at:isOrdered:)#func#<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool) -> Int?
状态与副作用：无
并发及生命周期：随 hover 更新同步求值
边界条件：有序二分；乱序线性
算法及性能：有序 O(log n)，乱序 O(n)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-selectedindex-closure-selectedtime-flatmap-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.selectedIndex.closure@selectedtime-flatmap#closure#closure(time)#callsite#selectedTime.flatMap</code>
完整签名：<code>(Double) -> Int?</code>；起止行：88-88；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.selectedIndex#accessor(get)#() -> Int?</code>；语法位置/触发条件：selectedTime.flatMap[1]；捕获值：Swift Optional.flatMap；调用 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex(_:to:at:isOrdered:)#func#<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool) -> Int?；输入输出及状态变化：在悬停时间存在时进行最近样本查询；结果 time：相对秒数；状态 捕获 samples、samplesAreOrdered；time 是输入
功能与设计目的：selectedTime 非空时将悬停秒数交给最近样本查询，并传播其可选索引。
输入参数：在悬停时间存在时进行最近样本查询
返回值与错误：time：相对秒数；无抛出
实现流程：nearestSampleIndex 返回值或 nil
调用关系：将 samples/time/时间 getter/order flag 传入 nearestSampleIndex
状态与副作用：无
并发及生命周期：状态读取时同步执行
边界条件：nil 时不进入查询
算法及性能：O(log n) 或 O(n)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-selectedindex-closure-selectedtime-flatmap-closure-selectedtime-flatmap-time-in-nearestsampleindex-samples-to-time-at-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.selectedIndex.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-samples-to-time-at#closure#closure($0)#callsite#selectedTime.flatMap { time in nearestSampleIndex(samples, to: time, at:</code>
完整签名：<code>(CaptureSample) -> Double</code>；起止行：88-88；访问级别：继承 private
父实现体：CaptureTraceView.selectedIndex.closure@selectedtime-flatmap；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.selectedIndex.closure@selectedtime-flatmap#closure#closure(time)#callsite#selectedTime.flatMap</code>。
功能与设计目的：为最近样本查询提供 CaptureSample.t 秒数，不重排样本。
输入参数：取样本相对时间作为搜索键
返回值与错误：sample：候选样本；无抛出
实现流程：返回 sample.t
调用关系：读取 t
状态与副作用：无
并发及生命周期：搜索期间同步执行
边界条件：不对输入重排
算法及性能：O(1) 每次
需求及验证证据：R-10；无直接测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-selectedstatistics-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.selectedStatistics#getter#private var selectedStatistics: CaptureStatistics { get }</code>
完整签名：<code>() -> CaptureStatistics</code>；起止行：90-92；访问级别：private
功能与设计目的：选择当前范围统计或全段保留样本统计
输入参数：无
返回值与错误：rangeStatistics 优先，否则 fullStatistics；无错误；无抛出
实现流程：可选值 nil-coalescing
调用关系：CaptureTraceView.body 缺测/共用信息行
状态与副作用：无
并发及生命周期：视图计算时读取
边界条件：两份统计都不覆盖未保留点的区间统计
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-value-at-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.value(at:)#method#private func value(at index: Int) -> Double</code>
完整签名：<code>(at index: Int) -> Double</code>；起止行：93-96；访问级别：private
功能与设计目的：取单个索引对应的当前绘图指标值
输入参数：index：samples 下标
返回值与错误：sharedPassenger 返回 -1；Wh/mAh 取 cumulative；其余调用 CaptureMetric.value；无错误；无抛出
实现流程：先排除 sharedPassenger→按指标取累计或瞬时值
调用关系：body 的 Chart 和 tooltip；被调 src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureMetric.value(_:)#func#(_ sample: CaptureSample) -> Double
状态与副作用：无
并发及生命周期：同步读取
边界条件：index 必须在 samples/cumulative 范围；只按 sharedPassenger 屏蔽
算法及性能：O(1)
需求及验证证据：R-10；testSharedChannelOwnerAndPassengerSamplesAreIdentified 仅测 Core 标记；未运行；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#getter#var body: some View { get }</code>
完整签名：<code>() -> some View</code>；起止行：98-273；访问级别：internal
功能与设计目的：展示单口曲线、选区统计、缺测提示与最近读数
输入参数：无
返回值与错误：View；无错误；无抛出
实现流程：覆盖状态/指标切换→Chart 分段标记→hover tooltip→双轴→范围文字和读数
调用关系：SwiftUI View 动态读取；使用 color/upperBound/selectedIndex/selectedStatistics/value(at:)
状态与副作用：hover/范围/指标写入 @ViewState
并发及生命周期：SwiftUI 构建与 Chart 事件期间同步执行；状态随 View identity
边界条件：只用保留样本；间隔>1.5秒灰带；负值断点不绘制；空载样本零值保留
算法及性能：绘图 O(n)，hover O(log n) 有序或 O(n) 乱序；n≤7200
需求及验证证据：R-10；testGapIsSkipped、testIdleDoesNotCount、testSharedChannelOwnerAndPassengerSamplesAreIdentified（Core 间接证据）；未运行；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)</code>
完整签名：<code>() -> ViewContent</code>；起止行：99-269；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.content[1]；捕获值：SwiftUI VStack ViewBuilder；调用 value(at:)；输入输出及状态变化：排列标题、指标、Chart、选区摘要和当前读数；结果 无；状态 捕获 self 和 ViewState
功能与设计目的：在父视图的 VStack.content[1] 中排列标题、指标、Chart、选区摘要和当前读数。
输入参数：排列标题、指标、Chart、选区摘要和当前读数
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：按源码顺序构建 header→metric buttons→Chart→selection summary→readout
状态与副作用：子事件可改 metric/selectedTime/selectedRange
并发及生命周期：View 更新时同步求值
边界条件：内容依 retained samples
算法及性能：O(n) 图表内容
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：100-112；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.header.HStack.content[1]；捕获值：SwiftUI HStack builder；输入输出及状态变化：排列端口名与采样覆盖说明；结果 无；状态 捕获 color、port、accumulator、samples、gaps
功能与设计目的：在父视图的 VStack.header.HStack.content[1] 中排列端口名与采样覆盖说明。
输入参数：排列端口名与采样覆盖说明
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：圆点/名称→覆盖文本和缺测说明
状态与副作用：无
并发及生命周期：视图构建时同步求值
边界条件：文案反映 accumulator.sampleCount 与 samples.count
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>
完整签名：<code>() -> ViewContent</code>；起止行：101-110；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.header.VStack.content[1]；捕获值：SwiftUI VStack builder；输入输出及状态变化：竖排标题及覆盖文字；结果 无；状态 捕获 accumulator、samples、gaps、port
功能与设计目的：在父视图的 VStack.header.VStack.content[1] 中竖排标题及覆盖文字。
输入参数：竖排标题及覆盖文字
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：HStack 端口标题→Text coverage
状态与副作用：无
并发及生命周期：视图构建时同步求值
边界条件：完整与截断提示由 hasCompleteSamples 决定
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-vstack-alignment-leading-spacing-4-closure-hstack-spacing-7-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@vstack-alignment-leading-spacing-4.closure@hstack-spacing-7#closure#closure()#callsite#HStack(spacing: 7)</code>
完整签名：<code>() -> ViewContent</code>；起止行：102-105；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.header.title.HStack.content[1]；捕获值：SwiftUI HStack builder；调用 PortData.portName；输入输出及状态变化：显示端口颜色圆点与名称；结果 无；状态 捕获 color、port
功能与设计目的：在父视图的 VStack.header.title.HStack.content[1] 中显示端口颜色圆点与名称。
输入参数：显示端口颜色圆点与名称
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：Circle→PortData.portName(port+1) 与标题文字
状态与副作用：无
并发及生命周期：构建时触发
边界条件：port 为 0 起始索引
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>
完整签名：<code>() -> ViewContent</code>；起止行：113-122；访问级别：继承 internal
父实现体：<code>CaptureTraceView.body</code>；语法位置/触发条件：指标选择按钮容器在 body 求值时构建
功能与设计目的：把 CaptureMetric.allCases 展示为一排指标选择按钮
输入参数：无显式参数；读取父视图的 metric 与 color
返回值与错误：返回 ViewContent；不抛出错误
实现流程：创建 HStack(spacing: 4)，内部 ForEach 为每个 CaptureMetric 建立按钮
调用关系：CaptureTraceView.body 构建此闭包；内部 ForEach 内容闭包生成各指标按钮
状态与副作用：该容器只读状态；实际选择状态由子按钮 action 写入 metric
并发及生命周期：SwiftUI 视图同步求值；没有独立任务或持久资源
边界条件：CaptureMetric.allCases 为空时容器为空；当前枚举提供固定指标集合
算法及性能：按指标数线性构造视图，指标集合固定且很小
需求及验证证据：对应图表指标切换需求；本轮未运行窗口交互验证。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-foreach-capturemetric-allcases-id-self-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturemetric-allcases-id-self#closure#closure(item)#callsite#ForEach(CaptureMetric.allCases, id: \.self)</code>
完整签名：<code>(CaptureMetric) -> ViewContent</code>；起止行：114-121；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.metricRow.ForEach.content[1]；捕获值：SwiftUI ForEach；内部 Button action/label callback；输入输出及状态变化：为五种指标生成按钮视图；结果 item：CaptureMetric；状态 捕获 metric、color
功能与设计目的：在父视图的 VStack.metricRow.ForEach.content[1] 中为五种指标生成按钮视图。
输入参数：为五种指标生成按钮视图
返回值与错误：item：CaptureMetric；无抛出
实现流程：ViewContent
调用关系：遍历 allCases→生成 Button
状态与副作用：无
并发及生命周期：元素构建时
边界条件：枚举固定五项
算法及性能：O(5)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-foreach-capturemetric-allcases-id-self-closure-button-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturemetric-allcases-id-self.closure@button#closure#closure()#callsite#Button</code>
完整签名：<code>() -> Void</code>；起止行：115-115；访问级别：继承 internal
父实现体：CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturemetric-allcases-id-self；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturemetric-allcases-id-self#closure#closure(item)#callsite#ForEach(CaptureMetric.allCases, id: \.self)</code>。
功能与设计目的：在父视图的 VStack.metricRow.ForEach.Button.action[1] 中切换到点击指标。
输入参数：切换到点击指标
返回值与错误：无；无抛出
实现流程：Void；无错误
调用关系：metric=item
状态与副作用：更新 @ViewState metric
并发及生命周期：用户点击时同步执行
边界条件：item 来自 CaptureMetric.allCases
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-foreach-capturemetric-allcases-id-self-closure-button-metric-item-label-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturemetric-allcases-id-self.closure@button-metric-item-label#closure#closure()#callsite#Button { metric = item } label:</code>
完整签名：<code>() -> ViewContent</code>；起止行：115-120；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.metricRow.ForEach.Button.label[2]；捕获值：SwiftUI Button label callback；输入输出及状态变化：绘制指标名称及选中样式；结果 无；状态 捕获 item、metric、color
功能与设计目的：在父视图的 VStack.metricRow.ForEach.Button.label[2] 中绘制指标名称及选中样式。
输入参数：绘制指标名称及选中样式
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：显示 item.rawValue，按 metric 选择背景和边框
状态与副作用：无
并发及生命周期：按钮渲染时
边界条件：只五种指标
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chart#closure#closure()#callsite#Chart</code>
完整签名：<code>() -> ChartContent</code>；起止行：123-180；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.content[1]；捕获值：读取父视图的 metric、selectedRange、gaps、samples 和 selectedIndex；无显式参数，输出 ChartContent
功能与设计目的：在父视图的 Chart.content[1] 中组合选区、缺测带、曲线和 hover 标记。
输入参数：组合选区、缺测带、曲线和 hover 标记
返回值与错误：无；无抛出
实现流程：ChartContent
调用关系：按源码顺序构造 selection/gaps/samples/selectedIndex 标记
状态与副作用：无
并发及生命周期：Charts 构建时同步求值
边界条件：Wh/mAh 只画 hasMeasuredInterval；负值不画
算法及性能：O(n) Chart marks
需求及验证证据：R-10；无 SwiftUI/Charts 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-foreach-gaps-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@foreach-gaps#closure#closure(gap)#callsite#ForEach(gaps)</code>
完整签名：<code>(TraceGap) -> ChartContent</code>；起止行：130-134；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.ForEach.gaps.content[1]；捕获值：SwiftUI ForEach 和 Charts；读取 TraceGap.id；输入输出及状态变化：把缺测时间段绘成灰带；结果 gap：TraceGap；状态 gap 输入；读取 upperBound
功能与设计目的：在父视图的 Chart.ForEach.gaps.content[1] 中把缺测时间段绘成灰带。
输入参数：把缺测时间段绘成灰带
返回值与错误：gap：TraceGap；无抛出
实现流程：ChartContent
调用关系：以 gap.start/end 生成 RectangleMark
状态与副作用：无
并发及生命周期：逐 gap 绘制
边界条件：仅时间差超过 1.5 秒生成
算法及性能：O(g)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-foreach-samples-indices-id-self-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@foreach-samples-indices-id-self#closure#closure(index)#callsite#ForEach(samples.indices, id: \.self)</code>
完整签名：<code>(Int) -> ChartContent</code>；起止行：135-150；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.ForEach.samples.content[1]；捕获值：SwiftUI ForEach/Charts；调用 src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.value(at:)#func#(at index: Int) -> Double；输入输出及状态变化：逐点决定是否绘制 AreaMark 与 LineMark；结果 index：样本下标；状态 捕获 samples、value、segments、cumulative、metric、color
功能与设计目的：在父视图的 Chart.ForEach.samples.content[1] 中逐点决定是否绘制 AreaMark 与 LineMark。
输入参数：逐点决定是否绘制 AreaMark 与 LineMark
返回值与错误：index：样本下标；无抛出
实现流程：ChartContent；不符合条件时没有标记
调用关系：读取 sample/value/segment→过滤负值或未测累计区间→单调插值分段绘制
状态与副作用：无
并发及生命周期：Chart 重算时逐点执行
边界条件：只看 retained samples；sharedPassenger 跳过
算法及性能：O(1) 每点，总 O(n)
需求及验证证据：R-10；testGapIsSkipped 间接覆盖间隔积分；未运行；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-annotation-position-top-spacing-8-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@annotation-position-top-spacing-8-overflowresolution-init-x-fit-to-chart-y-fit-to-chart#closure#closure()#callsite#.annotation(position: .top, spacing: 8, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart)))</code>
完整签名：<code>() -> ViewContent</code>；起止行：157-174；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.selectedIndex.RuleMark.annotation[1]；捕获值：Charts RuleMark annotation callback；输入输出及状态变化：显示悬停样本详细提示；结果 无；状态 捕获 sample、value、metric
功能与设计目的：在父视图的 Chart.selectedIndex.RuleMark.annotation[1] 中显示悬停样本详细提示。
输入参数：显示悬停样本详细提示
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：显示秒数和状态→V/A→非共享时当前指标值
状态与副作用：无
并发及生命周期：selectedIndex 有值时显示
边界条件：共用通道不显示当前指标行
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-annotation-position-top-spacing-8-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@annotation-position-top-spacing-8-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>
完整签名：<code>() -> ViewContent</code>；起止行：158-170；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.annotation.VStack.content[1]；捕获值：SwiftUI VStack builder；输入输出及状态变化：排列 tooltip 的时刻、状态、电压电流和指标值；结果 无；状态 捕获 sample、value、metric
功能与设计目的：在父视图的 Chart.annotation.VStack.content[1] 中排列 tooltip 的时刻、状态、电压电流和指标值。
输入参数：排列 tooltip 的时刻、状态、电压电流和指标值
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：按源码顺序创建三个展示区
状态与副作用：无
并发及生命周期：annotation 构建时
边界条件：共享通道省略指标值
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-annotation-position-top-spacing-8-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-vstack-alignment-leading-spacing-5-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@annotation-position-top-spacing-8-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-5.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：159-164；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.annotation.VStack.HStack.content[1]；捕获值：SwiftUI HStack builder；输入输出及状态变化：并排展示相对时间与输出状态；结果 无；状态 捕获 sample
功能与设计目的：在父视图的 Chart.annotation.VStack.HStack.content[1] 中并排展示相对时间与输出状态。
输入参数：并排展示相对时间与输出状态
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：格式化 sample.t→判断共用/输出/空载
状态与副作用：无
并发及生命周期：tooltip 构建时
边界条件：共用状态优先
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartplotstyle-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartplotstyle#closure#closure($0)#callsite#.chartPlotStyle</code>
完整签名：<code>(ChartPlotContent) -> ChartPlotContent</code>；起止行：183-183；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartPlotStyle[1]；捕获值：Charts chartPlotStyle dynamic callback；输入输出及状态变化：裁切图表绘图区；结果 plot：Charts plot content；状态 无显式捕获；plot 输入
功能与设计目的：在父视图的 Chart.chartPlotStyle[1] 中裁切图表绘图区。
输入参数：裁切图表绘图区
返回值与错误：plot：Charts plot content；无抛出
实现流程：clipped 后的 plot
调用关系：调用 clipped()
状态与副作用：返回修饰 plot
并发及生命周期：布局期间
边界条件：影响绘制裁切，不改数据
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartxaxis-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartxaxis#closure#closure()#callsite#.chartXAxis</code>
完整签名：<code>() -> AxisContent</code>；起止行：185-195；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxis.content[1]；捕获值：Charts chartXAxis builder；输入输出及状态变化：设置相对秒横轴刻度；结果 无；状态 捕获 Theme
功能与设计目的：在父视图的 Chart.chartXAxis.content[1] 中设置相对秒横轴刻度。
输入参数：设置相对秒横轴刻度
返回值与错误：无；无抛出
实现流程：AxisContent
调用关系：自动约四刻度；把 Double 格式化成分:秒
状态与副作用：无
并发及生命周期：轴布局时触发
边界条件：横轴单位秒，显示分:秒
算法及性能：O(1) 刻度
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartxaxis-closure-axismarks-values-automatic-desiredcount-4-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-4#closure#closure(value)#callsite#AxisMarks(values: .automatic(desiredCount: 4))</code>
完整签名：<code>(AxisMarkValues) -> AxisContent</code>；起止行：186-194；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxis.AxisMarks.value[1]；捕获值：Charts AxisMarks dynamic callback；输入输出及状态变化：为横轴刻度提供标签；结果 value：AxisMarkValues；状态 value 输入
功能与设计目的：在父视图的 Chart.chartXAxis.AxisMarks.value[1] 中为横轴刻度提供标签。
输入参数：为横轴刻度提供标签
返回值与错误：value：AxisMarkValues；无抛出
实现流程：AxisContent
调用关系：取 Double 秒并构造 AxisValueLabel
状态与副作用：无
并发及生命周期：每刻度触发
边界条件：非 Double 不渲染标签
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartxaxis-closure-axismarks-values-automatic-desiredcount-4-closure-axisvaluelabel-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-4.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel</code>
完整签名：<code>() -> ViewContent</code>；起止行：187-193；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxis.AxisMarks.AxisValueLabel.content[1]；捕获值：Charts AxisValueLabel callback；输入输出及状态变化：画分:秒标签；结果 无；状态 捕获 seconds
功能与设计目的：在父视图的 Chart.chartXAxis.AxisMarks.AxisValueLabel.content[1] 中画分:秒标签。
输入参数：画分:秒标签
返回值与错误：无；无抛出
实现流程：ViewContent；不能转 Double 时为空
调用关系：Int 秒拆分钟/秒并格式化
状态与副作用：无
并发及生命周期：刻度绘制时
边界条件：显示整秒
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartxaxislabel-alignment-trailing-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartxaxislabel-alignment-trailing#closure#closure()#callsite#.chartXAxisLabel(alignment: .trailing)</code>
完整签名：<code>() -> ViewContent</code>；起止行：196-198；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxisLabel.content[1]；捕获值：Charts chartXAxisLabel dynamic callback；输入输出及状态变化：显示采集时间单位说明；结果 无；状态 无
功能与设计目的：在父视图的 Chart.chartXAxisLabel.content[1] 中显示采集时间单位说明。
输入参数：显示采集时间单位说明
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：固定“采集时间 · 分:秒”文本
状态与副作用：无
并发及生命周期：轴布局时
边界条件：固定文案
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartyaxis-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartyaxis#closure#closure()#callsite#.chartYAxis</code>
完整签名：<code>() -> AxisContent</code>；起止行：199-210；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartYAxis.content[1]；捕获值：Charts chartYAxis builder；输入输出及状态变化：设置当前指标 y 轴刻度与单位；结果 无；状态 捕获 axes、metric
功能与设计目的：在父视图的 Chart.chartYAxis.content[1] 中设置当前指标 y 轴刻度与单位。
输入参数：设置当前指标 y 轴刻度与单位
返回值与错误：无；无抛出
实现流程：AxisContent
调用关系：取 axes[metric.index].ticks→网格→数值和 unit 标签
状态与副作用：无
并发及生命周期：metric 变化时重建
边界条件：每指标独立 PowerAxis
算法及性能：O(t)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartyaxis-closure-axismarks-position-leading-values-axes-metric-index-ticks-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartyaxis.closure@axismarks-position-leading-values-axes-metric-index-ticks#closure#closure(value)#callsite#AxisMarks(position: .leading, values: axes[metric.index].ticks)</code>
完整签名：<code>(AxisMarkValues) -> AxisContent</code>；起止行：200-209；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartYAxis.AxisMarks.value[1]；捕获值：Charts AxisMarks callback；输入输出及状态变化：生成纵轴网格线及数值标签；结果 value：AxisMarkValues；状态 捕获 metric
功能与设计目的：在父视图的 Chart.chartYAxis.AxisMarks.value[1] 中生成纵轴网格线及数值标签。
输入参数：生成纵轴网格线及数值标签
返回值与错误：value：AxisMarkValues；无抛出
实现流程：AxisContent
调用关系：GridLine→可读 Double 时 AxisValueLabel
状态与副作用：无
并发及生命周期：每刻度执行
边界条件：刻度来自 metric 对应的 ticks
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartyaxis-closure-axismarks-position-leading-values-axes-metric-index-ticks-closure-axisvaluelabel-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartyaxis.closure@axismarks-position-leading-values-axes-metric-index-ticks.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel</code>
完整签名：<code>() -> ViewContent</code>；起止行：203-208；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartYAxis.AxisMarks.AxisValueLabel.content[1]；捕获值：Charts AxisValueLabel callback；输入输出及状态变化：格式化纵轴数值并附单位；结果 无；状态 捕获 number、metric
功能与设计目的：在父视图的 Chart.chartYAxis.AxisMarks.AxisValueLabel.content[1] 中格式化纵轴数值并附单位。
输入参数：格式化纵轴数值并附单位
返回值与错误：无；无抛出
实现流程：ViewContent；不能转 Double 时为空
调用关系：number 格式化 0...2 位→追加 unit
状态与副作用：无
并发及生命周期：标签渲染时
边界条件：单位由 CaptureMetric.unit
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartoverlay-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartoverlay#closure#closure(proxy)#callsite#.chartOverlay</code>
完整签名：<code>(ChartProxy) -> ViewContent</code>；起止行：214-230；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartOverlay[1]；捕获值：Charts chartOverlay callback；后代调用 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex(_:to:at:isOrdered:)#func#<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool) -> Int?；输入输出及状态变化：创建悬停响应层；结果 proxy：ChartProxy；状态 捕获 samples、samplesAreOrdered、selectedTime
功能与设计目的：在父视图的 Chart.chartOverlay[1] 中创建悬停响应层。
输入参数：创建悬停响应层
返回值与错误：proxy：ChartProxy；无抛出
实现流程：ViewContent
调用关系：创建 GeometryReader 与 onContinuousHover
状态与副作用：hover 改 selectedTime
并发及生命周期：图表布局时安装，指针事件触发
边界条件：只处理 plotFrame 内坐标
算法及性能：搜索 O(log n)/O(n)
需求及验证证据：R-10；无 hover 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartoverlay-closure-geometryreader-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartoverlay.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>
完整签名：<code>(GeometryProxy) -> ViewContent</code>；起止行：215-229；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartOverlay.GeometryReader.content[1]；捕获值：SwiftUI GeometryReader callback；输入输出及状态变化：将几何信息交给透明命中面；结果 geometry：GeometryProxy；状态 捕获 proxy
功能与设计目的：在父视图的 Chart.chartOverlay.GeometryReader.content[1] 中将几何信息交给透明命中面。
输入参数：将几何信息交给透明命中面
返回值与错误：geometry：GeometryProxy；无抛出
实现流程：ViewContent
调用关系：配置 Color.clear/contentShape/hover handler
状态与副作用：无
并发及生命周期：布局阶段执行
边界条件：只命中绘图区
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartoverlay-closure-geometryreader-closure-color-clear-contentshape-rectangle-oncontinuoushover-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover#closure#closure(phase)#callsite#Color.clear.contentShape(Rectangle()).onContinuousHover</code>
完整签名：<code>(HoverPhase) -> Void</code>；起止行：216-228；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartOverlay.GeometryReader.onContinuousHover[1]；捕获值：SwiftUI onContinuousHover；调用 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex(_:to:at:isOrdered:)#func#<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool) -> Int?；输入输出及状态变化：将鼠标位置转换为最近样本并管理选中时刻；结果 phase：HoverPhase；状态 捕获 proxy、geometry、samples、samplesAreOrdered、selectedTime
功能与设计目的：在父视图的 Chart.chartOverlay.GeometryReader.onContinuousHover[1] 中将鼠标位置转换为最近样本并管理选中时刻。
输入参数：将鼠标位置转换为最近样本并管理选中时刻
返回值与错误：phase：HoverPhase；无抛出
实现流程：Void；有效 hover 设 time，无效/ended 清 nil
调用关系：检查 plotFrame→取 X 时间→nearestSampleIndex→selectedTime
状态与副作用：修改 selectedTime
并发及生命周期：鼠标进入/移动/离开时同步执行
边界条件：仅 plotFrame 内、有效 X 和有效样本建立 selection
算法及性能：有序 O(log n)，乱序 O(n)
需求及验证证据：R-10；无 UI hover 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-chartoverlay-closure-geometryreader-closure-color-clear-contentshape-rectangle-oncontinuoushover-closure-let-index-nearestsampleindex-samples-to-time-at-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover.closure@let-index-nearestsampleindex-samples-to-time-at#closure#closure($0)#callsite#let index = nearestSampleIndex(samples, to: time, at:</code>
完整签名：<code>(CaptureSample) -> Double</code>；起止行：221-221；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartOverlay.onContinuousHover.nearestSampleIndex.at[1]；捕获值：被 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex(_:to:at:isOrdered:)#func#<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool) -> Int? 回调；输入输出及状态变化：提取相对秒用于最近点查找；结果 sample：CaptureSample；状态 无额外捕获
功能与设计目的：在父视图的 Chart.chartOverlay.onContinuousHover.nearestSampleIndex.at[1] 中提取相对秒用于最近点查找。
输入参数：提取相对秒用于最近点查找
返回值与错误：sample：CaptureSample；无抛出
实现流程：返回 sample.t
调用关系：读取 t
状态与副作用：无
并发及生命周期：搜索时
边界条件：不排序
算法及性能：O(1)
需求及验证证据：R-10；无直接测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-5-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-5#closure#closure()#callsite#VStack(alignment: .leading, spacing: 5)</code>
完整签名：<code>() -> ViewContent</code>；起止行：231-242；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.selectionStats.content[1]；捕获值：SwiftUI VStack builder；读取 selectedStatistics；输入输出及状态变化：显示选区范围、缺测秒及共享通道标记；结果 无；状态 捕获 selectedRange、selectedStatistics、metric、color
功能与设计目的：在父视图的 VStack.selectionStats.content[1] 中显示选区范围、缺测秒及共享通道标记。
输入参数：显示选区范围、缺测秒及共享通道标记
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：HStack 范围标签/清除按钮→统计说明
状态与副作用：Button 清 selectedRange
并发及生命周期：视图更新/用户点击
边界条件：统计基于保留样本
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-5-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-5.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：232-238；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.selectionStats.HStack.content[1]；捕获值：SwiftUI HStack builder；输入输出及状态变化：排列保留区间说明及清除选区；结果 无；状态 捕获 selectedRange、color
功能与设计目的：在父视图的 VStack.selectionStats.HStack.content[1] 中排列保留区间说明及清除选区。
输入参数：排列保留区间说明及清除选区
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：区间有值格式化，否则显示保留采样区间；按需按钮
状态与副作用：按钮清选区
并发及生命周期：状态变化时重建
边界条件：范围为相对秒闭区间
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-5-closure-hstack-closure-text-selectedrange-map-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-5.closure@hstack.closure@text-selectedrange-map#closure#closure($0)#callsite#Text(selectedRange.map</code>
完整签名：<code>(ClosedRange<Double>) -> String</code>；起止行：233-233；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：selectionStats.selectedRange.map.label[1]；捕获值：Swift Optional.map；输入输出及状态变化：格式化范围两端秒数；结果 range：Double 闭区间；状态 range 输入
功能与设计目的：在父视图的 selectionStats.selectedRange.map.label[1] 中格式化范围两端秒数。
输入参数：格式化范围两端秒数
返回值与错误：range：Double 闭区间；无抛出
实现流程：返回字符串
调用关系：格式化 lowerBound 与 upperBound
状态与副作用：无
并发及生命周期：非 nil 时同步执行
边界条件：单位 s
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-5-closure-hstack-closure-button-select-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-5.closure@hstack.closure@button-select#closure#closure()#callsite#Button("清除选区") { select</code>
完整签名：<code>() -> Void</code>；起止行：236-236；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：selectionStats.Button.clear.action[1]；捕获值：SwiftUI Button action；输入输出及状态变化：清除选择区间；结果 无；状态 捕获 selectedRange
功能与设计目的：在父视图的 selectionStats.Button.clear.action[1] 中清除选择区间。
输入参数：清除选择区间
返回值与错误：无；无抛出
实现流程：Void；无错误
调用关系：selectedRange=nil
状态与副作用：更新 ViewState
并发及生命周期：用户点击时
边界条件：只清范围
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-overlay-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@overlay#closure#closure()#callsite#.overlay</code>
完整签名：<code>() -> ViewContent</code>；起止行：244-248；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.selectionStats.overlay[1]；捕获值：SwiftUI overlay callback；输入输出及状态变化：无保留样本时显示等待采样；结果 无；状态 捕获 samples
功能与设计目的：在父视图的 VStack.selectionStats.overlay[1] 中无保留样本时显示等待采样。
输入参数：无保留样本时显示等待采样
返回值与错误：无；无抛出
实现流程：空 samples 时 Text，否则无覆盖
调用关系：判断 samples.isEmpty
状态与副作用：无
并发及生命周期：样本更新时求值
边界条件：只看 retained samples
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-sig2"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack#occurrence#2</code>
完整签名：<code>() -> ViewContent</code>；起止行：251-268；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.hoverReadout.HStack.content[1]；捕获值：SwiftUI HStack builder；调用 value(at:)；输入输出及状态变化：显示选中点读数或移动指针提示；结果 无；状态 捕获 samples、selectedIndex、metric
功能与设计目的：在父视图的 VStack.hoverReadout.HStack.content[1] 中显示选中点读数或移动指针提示。
输入参数：显示选中点读数或移动指针提示
返回值与错误：无；无抛出
实现流程：ViewContent
调用关系：selectedIndex 有值显示相对秒/指标/状态，否则显示样本数提示
状态与副作用：无
并发及生命周期：hover 状态更新后重建
边界条件：共用显示共用计量；负功率显示缺测
算法及性能：O(1)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-onchange-of-selectedrange-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@onchange-of-selectedrange#closure#closure(range)#callsite#.onChange(of: selectedRange)</code>
完整签名：<code>(ClosedRange<Double>?, ClosedRange<Double>?) -> Void</code>；起止行：270-272；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：onChange.selectedRange[1]；捕获值：SwiftUI onChange callback；调用 src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.statistics(in:)#func#(in range: ClosedRange<Double>?) -> CaptureStatistics；输入输出及状态变化：选区变化时更新 CaptureStatistics 缓存；结果 old/new：可空闭区间；状态 捕获 accumulator、rangeStatistics
功能与设计目的：在父视图的 onChange.selectedRange[1] 中选区变化时更新 CaptureStatistics 缓存。
输入参数：选区变化时更新 CaptureStatistics 缓存
返回值与错误：old/new：可空闭区间；无抛出
实现流程：Void；新值 nil 则缓存 nil，否则由 map 算 statistics
调用关系：赋值 rangeStatistics
状态与副作用：更新 rangeStatistics
并发及生命周期：selectedRange 变化后同步执行
边界条件：统计仅样本数组
算法及性能：O(n)
需求及验证证据：R-10；Core CaptureTests 的 gap/idle 用例间接覆盖；未运行；验证未运行。

<a id="sym-capturetraceview-capturetraceview-body-closure-onchange-of-selectedrange-closure-rangestatistics-range-map-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body.closure@onchange-of-selectedrange.closure@rangestatistics-range-map#closure#closure($0)#callsite#rangeStatistics = range.map</code>
完整签名：<code>(ClosedRange<Double>) -> CaptureStatistics</code>；起止行：271-271；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CaptureTraceView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：onChange.range.map.statistics[1]；捕获值：Swift Optional.map；调用 src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.statistics(in:)#func#(in range: ClosedRange<Double>?) -> CaptureStatistics；输入输出及状态变化：按非空新范围计算统计；结果 range：相对秒闭区间；状态 捕获 accumulator；range 输入
功能与设计目的：在父视图的 onChange.range.map.statistics[1] 中按非空新范围计算统计。
输入参数：按非空新范围计算统计
返回值与错误：range：相对秒闭区间；无抛出
实现流程：CaptureStatistics
调用关系：调用 accumulator.statistics(in:)
状态与副作用：无
并发及生命周期：onChange 回调中同步
边界条件：仅保留 samples
算法及性能：O(n)
需求及验证证据：R-10；testGapIsSkipped/testIdleDoesNotCount 间接支持；未运行；验证未运行。

<a id="sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-initializer-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:)#initializer#init(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil)</code>
完整签名：<code>(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil) -> Void</code>；起止行：290-309；访问级别：internal
功能与设计目的：从选定记录时窗建立四口报告模型与采样覆盖窗口
输入参数：selectedRecord：当前聚焦记录；records：同次归档记录；exportDirectory：可选固定导出目录
返回值与错误：设置 window、retainedWindow、ports、hasTruncatedSamples；无错误；无抛出
实现流程：window=selectedRecord日期→遍历保留 samples 求最早/最晚绝对时刻并裁切→无时间跨度时退回 window→构建四端口→标记样本是否截断
调用关系：调用 src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body#accessor(get)#() -> some View 与 src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#CaptureResultController.show(_:records:)#func#(_ result: CaptureResult, records: [CaptureResult]) -> Void；被调 src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#func#(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self
状态与副作用：遍历样本并创建四份报告模型
并发及生命周期：同步初始化；数组归报告 view
边界条件：window 是 selectedRecord.startedAt...endedAt；保留窗口夹在 window 内；仅 samples 代表曲线点
算法及性能：O(total retained samples + 四次 report build)；每记录至多 7200 保留点
需求及验证证据：R-10、R-11；无 CaptureReportPort.build 直接测试；testSampleCap 只测 Core 上限；验证未运行。

<a id="sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-closure-ports-1-4-map-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:).closure@ports-1-4-map#closure#closure($0)#callsite#ports = (1...4).map</code>
完整签名：<code>(Int) -> CaptureReportPort</code>；起止行：307-307；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:)#init#(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil) -> Void</code>；语法位置/触发条件：(1...4).map.portBuild[1]；捕获值：分配四个对象；输入输出及状态变化：port：1...4；结果 CaptureReportPort；状态 依序调用四次
功能与设计目的：按端口构造报告对象
输入参数：port：1...4
返回值与错误：CaptureReportPort；无抛出
实现流程：调用 CaptureReportPort.build
调用关系：Swift 标准库 map；调用 src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#func#(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self
状态与副作用：同步初始化
并发及生命周期：固定四端口
边界条件：四次报告构造，成本随记录与样本数
算法及性能：R-10、R-11
需求及验证证据：无报告构造测试；捕获 selectedRecord、records、window；port 输入；验证未运行。

<a id="sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-closure-hastruncatedsamples-records-contains-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:).closure@hastruncatedsamples-records-contains#closure#closure($0)#callsite#hasTruncatedSamples = records.contains</code>
完整签名：<code>(CaptureResult) -> Bool</code>；起止行：308-308；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:)#init#(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil) -> Void</code>；语法位置/触发条件：records.contains.truncated[1]；捕获值：无；输入输出及状态变化：record：记录；结果 返回 !hasCompleteSamples；状态 遍历 records
功能与设计目的：按需判断样本是否截断
输入参数：record：记录
返回值与错误：返回 !hasCompleteSamples；无抛出
实现流程：比较 stats.sampleCount 与 samples.count
调用关系：Swift 标准库 contains
状态与副作用：初始化同步短路执行
并发及生命周期：首个不完整记录后停止
边界条件：O(r) 最坏
算法及性能：R-11
需求及验证证据：CaptureTests.testSampleCap 间接证据，未运行；record 输入；验证未运行。

<a id="sym-capturetraceview-captureportreportview-reportrange-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.reportRange#getter#private var reportRange: ClosedRange<Date> { get }<Date> { get }<Date> { get }</code>
完整签名：<code>() -> ClosedRange<Date></code>；起止行：311-314；访问级别：private
功能与设计目的：将选区夹入完整报告时窗
输入参数：无
返回值与错误：选区 nil 返回 window，否则返回夹边范围；无错误；无抛出
实现流程：max(window.lowerBound, selection.lowerBound) 与 min(window.upperBound, selection.upperBound)
调用关系：body 的逐端口 totals closure
状态与副作用：无
并发及生命周期：按访问即时求值
边界条件：假设 Charts 给出有效闭区间
算法及性能：O(1)
需求及验证证据：R-11；无选区测试；验证未运行。

<a id="sym-capturetraceview-captureportreportview-axis-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.axis#getter#private var axis: PowerAxis { get }</code>
完整签名：<code>() -> PowerAxis</code>；起止行：316-318；访问级别：private
功能与设计目的：合并四口当前指标最大值形成共享 y 轴
输入参数：无
返回值与错误：PowerAxis；无错误；无抛出
实现流程：reduce maxima→调用 PowerAxis.init
调用关系：body Chart；调用 src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#init#(maximum: Double) -> Void
状态与副作用：无
并发及生命周期：指标改变后重算
边界条件：每个 maxima 至少五项
算法及性能：O(4)
需求及验证证据：R-10；无 UI 测试；验证未运行。

<a id="sym-capturetraceview-captureportreportview-axis-closure-poweraxis-maximum-ports-reduce-0-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.axis.closure@poweraxis-maximum-ports-reduce-0#closure#closure($0, $1)#callsite#PowerAxis(maximum: ports.reduce(0)</code>
完整签名：<code>(Double, CaptureReportPort) -> Double</code>；起止行：317-317；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.axis#accessor(get)#() -> PowerAxis</code>；语法位置/触发条件：ports.reduce.maximum[1]；捕获值：改局部累加器；输入输出及状态变化：partialResult：现有最大值；port：一个报告端口；结果 Double 最大值；状态 reduce 调用
功能与设计目的：归并当前指标最大值
输入参数：partialResult：现有最大值；port：一个报告端口
返回值与错误：Double 最大值；无抛出
实现流程：比较 current 与 port.maxima[metric.index]
调用关系：Swift 标准库 reduce
状态与副作用：读取 axis 时同步调用
并发及生命周期：四个端口、五指标下标
边界条件：O(4)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 metric；port/partialResult 输入；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-getter-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#getter#var body: some View { get }</code>
完整签名：<code>() -> some View</code>；起止行：320-492；访问级别：internal
功能与设计目的：展示四口报告曲线、局部/全程统计、样本明细入口和 CSV 导出
输入参数：无
返回值与错误：View；无错误；无抛出
实现流程：标题/指标/图例/菜单→截断说明→Chart→逐口 totals→选区日期；指标变化清除选择；记录选择打开 sheet
调用关系：SwiftUI View 动态调用；调用 src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.value(_:)#func#(_ point: CaptureReportPoint) -> Double、src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:)#func#(in range: ClosedRange<Date>) -> CaptureReportTotals、CapturePortReportView.exportCSV()
状态与副作用：metric、selectedRange、sampleRecord、导出状态随交互变化；不改 archive records
并发及生命周期：SwiftUI/Charts 回调同步执行；状态随 View identity
边界条件：完整记录 totals 可用全程累计；Chart 和 partial totals 限保留样本；共享通道不拆单口
算法及性能：点绘制 O(p)，每端口 range totals 取决 pieces/samples
需求及验证证据：R-10、R-11；未找到四口报告视图测试；未运行；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview#closure#closure()#callsite#ScrollView</code>
完整签名：<code>() -> ViewContent</code>；起止行：321-485；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ScrollView.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 SwiftUI 构建时
功能与设计目的：建立可滚动报告根内容
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：创建包含所有报告区块的 VStack
调用关系：SwiftUI ScrollView ViewBuilder
状态与副作用：报告重绘时求值
并发及生命周期：时窗由 selectedRecord 决定
边界条件：O(p) 图表数据
算法及性能：R-10、R-11
需求及验证证据：无 UI 测试；捕获 self；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18#closure#closure()#callsite#VStack(alignment: .leading, spacing: 18)</code>
完整签名：<code>() -> ViewContent</code>；起止行：322-483；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ScrollView.VStack.content[1]；捕获值：交互副作用在子 closure；输入输出及状态变化：无；结果 ViewContent；状态 构建时
功能与设计目的：排列标题、操作、图表和统计
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：按源码顺序调用各 builder
调用关系：SwiftUI VStack
状态与副作用：View 更新时同步
并发及生命周期：数据由 init 的 ports/records 给出
边界条件：O(p)
算法及性能：R-10、R-11
需求及验证证据：无 UI 测试；捕获 selectedRecord、records、ports、状态；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>
完整签名：<code>() -> ViewContent</code>；起止行：323-328；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.title.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 构建时
功能与设计目的：绘制报告标题、设备名与报告期
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：标题→deviceLabel→CaptureArchiveEntry.periodText
调用关系：SwiftUI VStack
状态与副作用：渲染时
并发及生命周期：periodText 代表所选记录时段
边界条件：O(1)
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 selectedRecord；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>
完整签名：<code>() -> ViewContent</code>；起止行：329-338；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.metricRow.HStack.content[1]；捕获值：action 更新 metric；输入输出及状态变化：无；结果 ViewContent；状态 构建时
功能与设计目的：排列五种指标按钮
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：ForEach allCases
调用关系：SwiftUI HStack
状态与副作用：构建/点击
并发及生命周期：指标限定五类
边界条件：O(5)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-foreach-capturereportmetric-allcases-id-self-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturereportmetric-allcases-id-self#closure#closure(item)#callsite#ForEach(CaptureReportMetric.allCases, id: \.self)</code>
完整签名：<code>(CaptureReportMetric) -> ViewContent</code>；起止行：330-337；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.metricRow.ForEach.content[1]；捕获值：无；输入输出及状态变化：item：指标；结果 ViewContent；状态 生成项时
功能与设计目的：为每类指标构造按钮
输入参数：item：指标
返回值与错误：ViewContent；无抛出
实现流程：rawValue 及选中样式
调用关系：SwiftUI ForEach
状态与副作用：逐项构建
并发及生命周期：五枚举项
边界条件：O(1) 每项
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 item、metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-foreach-capturereportmetric-allcases-id-self-closure-button-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturereportmetric-allcases-id-self.closure@button#closure#closure()#callsite#Button</code>
完整签名：<code>() -> Void</code>；起止行：331-331；访问级别：继承 internal
父实现体：CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturereportmetric-allcases-id-self；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturereportmetric-allcases-id-self#closure#closure(item)#callsite#ForEach(CaptureReportMetric.allCases, id: \.self)</code>。
功能与设计目的：设置当前 metric
输入参数：无
返回值与错误：Void；无错误；无抛出
实现流程：metric=item
调用关系：SwiftUI Button action
状态与副作用：用户点击
并发及生命周期：只选枚举 case
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 item、metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-4-closure-foreach-capturereportmetric-allcases-id-self-closure-button-metric-item-label-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-4.closure@foreach-capturereportmetric-allcases-id-self.closure@button-metric-item-label#closure#closure()#callsite#Button { metric = item } label:</code>
完整签名：<code>() -> ViewContent</code>；起止行：331-336；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ForEach.metric.Button.label[2]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 渲染
功能与设计目的：显示指标文本及选中样式
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：rawValue→条件背景边框
调用关系：SwiftUI Button label
状态与副作用：渲染时
并发及生命周期：仅视觉状态
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 item、metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-14-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14#closure#closure()#callsite#HStack(spacing: 14)</code>
完整签名：<code>() -> ViewContent</code>；起止行：339-346；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.portLegend.HStack.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 构建时
功能与设计目的：排列四个端口图例
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：ForEach ports
调用关系：SwiftUI HStack
状态与副作用：渲染时
并发及生命周期：ports 4项
边界条件：O(4)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 ports；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-14-closure-foreach-ports-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14.closure@foreach-ports#closure#closure(port)#callsite#ForEach(ports)</code>
完整签名：<code>(CaptureReportPort) -> ViewContent</code>；起止行：340-345；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.portLegend.ForEach.content[1]；捕获值：无；输入输出及状态变化：port：报告端口；结果 ViewContent；状态 生成时
功能与设计目的：显示一个端口颜色和名称
输入参数：port：报告端口
返回值与错误：ViewContent；无抛出
实现流程：Circle/PortData.portName
调用关系：SwiftUI ForEach
状态与副作用：逐项渲染
并发及生命周期：port 1...4
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 port；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-spacing-14-closure-foreach-ports-closure-hstack-spacing-5-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack-spacing-14.closure@foreach-ports.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>
完整签名：<code>() -> ViewContent</code>；起止行：341-344；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ForEach.port.HStack.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 构建时
功能与设计目的：横排图例色点和名称
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：Circle→Text
调用关系：SwiftUI HStack
状态与副作用：渲染时
并发及生命周期：合法 port
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 port；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：347-355；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.menuRow.HStack.content[1]；捕获值：Menu 设置 sampleRecord；按钮调用 exportCSV；输入输出及状态变化：无；结果 ViewContent；状态 菜单/点击时
功能与设计目的：排列采样明细菜单和导出按钮
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：Menu→Spacer→CSV Button
调用关系：SwiftUI HStack
状态与副作用：交互时触发
并发及生命周期：记录输入范围为 records
边界条件：O(r log r) 菜单排序
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 records、sampleRecord、exportCSV；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-menu-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu#closure#closure()#callsite#Menu("采样明细") {</code>
完整签名：<code>() -> MenuContent</code>；起止行：348-352；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：HStack.Menu.content[1]；捕获值：无；输入输出及状态变化：无；结果 MenuContent；状态 展开时
功能与设计目的：生成端口明细菜单项
输入参数：无
返回值与错误：MenuContent；无抛出
实现流程：排序记录→ForEach Button
调用关系：SwiftUI Menu builder
状态与副作用：菜单展开时
并发及生命周期：按 portIndex 升序
边界条件：O(r log r)
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 records；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-menu-closure-foreach-records-sorted-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu.closure@foreach-records-sorted#closure#closure($0, $1)#callsite#ForEach(records.sorted</code>
完整签名：<code>(CaptureResult, CaptureResult) -> Bool</code>；起止行：349-349；访问级别：继承 internal
父实现体：CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu#closure#closure()#callsite#Menu("采样明细") {</code>。
功能与设计目的：比较两个记录的端口号
输入参数：lhs/rhs：CaptureResult
返回值与错误：lhs.portIndex < rhs.portIndex；无抛出
实现流程：读取端口并比较
调用关系：Swift 标准库 sorted comparator
状态与副作用：排序时调用
并发及生命周期：同端口先后不另定义
边界条件：总排序 O(r log r)
算法及性能：R-11
需求及验证证据：无 UI 测试；无外捕获；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-menu-closure-foreach-records-sorted-0-portindex-1-portindex-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu.closure@foreach-records-sorted-0-portindex-1-portindex#closure#closure(record)#callsite#ForEach(records.sorted { $0.portIndex < $1.portIndex }) < $1.portIndex }) < $1.portIndex })</code>
完整签名：<code>(CaptureResult) -> ViewContent</code>；起止行：349-351；访问级别：继承 internal
父实现体：CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu#closure#closure()#callsite#Menu("采样明细") {</code>。
功能与设计目的：生成单条记录的菜单按钮
输入参数：record：CaptureResult
返回值与错误：ViewContent；无抛出
实现流程：按钮标题取 portName
调用关系：SwiftUI ForEach
状态与副作用：菜单展开渲染
并发及生命周期：records 中每条
边界条件：O(1)
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 sampleRecord；record 输入；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-hstack-closure-menu-closure-foreach-records-sorted-0-portindex-1-portindex-closure-button-portdata-portname-record-portindex-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@hstack.closure@menu.closure@foreach-records-sorted-0-portindex-1-portindex.closure@button-portdata-portname-record-portindex#closure#closure()#callsite#Button(PortData.portName(record.portIndex))</code>
完整签名：<code>() -> Void</code>；起止行：350-350；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Menu.ForEach.Button.action[1]；捕获值：更新 ViewState 并打开 sheet；输入输出及状态变化：无；结果 Void；无错误；状态 点击时
功能与设计目的：选择单端口采样记录
输入参数：无
返回值与错误：Void；无错误；无抛出
实现流程：sampleRecord=record
调用关系：SwiftUI Button action
状态与副作用：用户点击
并发及生命周期：记录来自当前 records
边界条件：O(1)
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 record、sampleRecord；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chart#closure#closure()#callsite#Chart</code>
完整签名：<code>() -> ChartContent</code>；起止行：368-392；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.content[1]；捕获值：无；输入输出及状态变化：无；结果 ChartContent；状态 Chart 构建
功能与设计目的：构造多端口指标图和选区矩形
输入参数：无
返回值与错误：ChartContent；无抛出
实现流程：双层 ForEach 画点；选区存在时画 RectangleMark
调用关系：Charts Chart builder；调用 src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.value(_:)#func#(_ point: CaptureReportPoint) -> Double
状态与副作用：图表更新时同步
并发及生命周期：负指标值不画；boundary 仅 Wh/mAh
边界条件：O(p)
算法及性能：R-10
需求及验证证据：无 UI 图表测试；捕获 ports、metric、selectedRange、axis；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-foreach-ports-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@foreach-ports#closure#closure(port)#callsite#ForEach(ports)</code>
完整签名：<code>(CaptureReportPort) -> ChartContent</code>；起止行：369-385；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.ForEach.ports.content[1]；捕获值：无；输入输出及状态变化：port：CaptureReportPort；结果 ChartContent；状态 逐项触发
功能与设计目的：遍历报告端口
输入参数：port：CaptureReportPort
返回值与错误：ChartContent；无抛出
实现流程：遍历该 port.points
调用关系：SwiftUI ForEach/Charts
状态与副作用：图表构建时
并发及生命周期：最多4口
边界条件：O(p)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 metric、selectedRange；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chart-closure-foreach-ports-closure-foreach-port-points-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chart.closure@foreach-ports.closure@foreach-port-points#closure#closure(point)#callsite#ForEach(port.points)</code>
完整签名：<code>(CaptureReportPoint) -> ChartContent</code>；起止行：370-384；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.ForEach.port.points.content[1]；捕获值：无；输入输出及状态变化：point：CaptureReportPoint；结果 ChartContent；不满足门槛为空；状态 Chart 逐点回调
功能与设计目的：为报告点生成面积/线曲线
输入参数：point：CaptureReportPoint
返回值与错误：ChartContent；不满足门槛为空；无抛出
实现流程：取 metric.value→检查 boundary/value→按 segment 绘制 AreaMark/LineMark
调用关系：SwiftUI/Charts；调用 src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.value(_:)#func#(_ point: CaptureReportPoint) -> Double
状态与副作用：每点绘制时
并发及生命周期：共享乘客被 Core value 标为负值；边界仅累计指标
边界条件：O(1) 每点
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 port、metric、Theme；point 输入；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartxaxis-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartxaxis#closure#closure()#callsite#.chartXAxis</code>
完整签名：<code>() -> AxisContent</code>；起止行：396-406；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxis.content[1]；捕获值：无；输入输出及状态变化：无；结果 AxisContent；状态 轴构建时
功能与设计目的：设置绝对时间横轴刻度
输入参数：无
返回值与错误：AxisContent；无抛出
实现流程：五刻度；按 retainedWindow 时长选显示格式
调用关系：Charts chartXAxis
状态与副作用：布局时
并发及生命周期：跨度 <300 秒显示秒，否则到分
边界条件：O(5)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 retainedWindow；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartxaxis-closure-axismarks-values-automatic-desiredcount-5-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-5#closure#closure(value)#callsite#AxisMarks(values: .automatic(desiredCount: 5))</code>
完整签名：<code>(AxisMarkValues) -> AxisContent</code>；起止行：397-405；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxis.AxisMarks.value[1]；捕获值：无；输入输出及状态变化：value：AxisMarkValues；结果 AxisContent；状态 刻度触发
功能与设计目的：将轴值转换为 Date 标签
输入参数：value：AxisMarkValues
返回值与错误：AxisContent；无抛出
实现流程：取 Date 并选择 FormatStyle
调用关系：Charts AxisMarks callback
状态与副作用：每刻度
并发及生命周期：非 Date 不显示
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 retainedWindow；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartxaxis-closure-axismarks-values-automatic-desiredcount-5-closure-axisvaluelabel-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-5.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel</code>
完整签名：<code>() -> ViewContent</code>；起止行：398-404；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxis.AxisMarks.AxisValueLabel.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 标签触发
功能与设计目的：输出日期轴标签
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：格式化 date
调用关系：Charts AxisValueLabel
状态与副作用：标签绘制
并发及生命周期：根据窗口时长决定到秒/分
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 date、retainedWindow；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartxaxislabel-alignment-trailing-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartxaxislabel-alignment-trailing#closure#closure()#callsite#.chartXAxisLabel(alignment: .trailing)</code>
完整签名：<code>() -> ViewContent</code>；起止行：407-409；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartXAxisLabel.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 Charts 请求
功能与设计目的：输出“采样时间”轴标题
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：构造固定文本
调用关系：Charts chartXAxisLabel
状态与副作用：布局时
并发及生命周期：固定标签
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；无；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartyaxis-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartyaxis#closure#closure()#callsite#.chartYAxis</code>
完整签名：<code>() -> AxisContent</code>；起止行：410-421；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartYAxis.content[1]；捕获值：无；输入输出及状态变化：无；结果 AxisContent；状态 轴重建
功能与设计目的：绘制共享 y 轴刻度与当前指标单位
输入参数：无
返回值与错误：AxisContent；无抛出
实现流程：遍历 axis.ticks 并添加单位
调用关系：Charts chartYAxis
状态与副作用：metric/axis 更新时
并发及生命周期：四端口共享上界
边界条件：O(t)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 axis、metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartyaxis-closure-axismarks-position-leading-values-axis-ticks-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks#closure#closure(value)#callsite#AxisMarks(position: .leading, values: axis.ticks)</code>
完整签名：<code>(AxisMarkValues) -> AxisContent</code>；起止行：411-420；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartYAxis.AxisMarks.value[1]；捕获值：无；输入输出及状态变化：value：AxisMarkValues；结果 AxisContent；状态 刻度触发
功能与设计目的：为纵轴刻度生成网格与数值标签
输入参数：value：AxisMarkValues
返回值与错误：AxisContent；无抛出
实现流程：GridLine→AxisValueLabel
调用关系：Charts AxisMarks callback
状态与副作用：每刻度
并发及生命周期：轴刻度来自 axis
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartyaxis-closure-axismarks-position-leading-values-axis-ticks-closure-axisvaluelabel-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel</code>
完整签名：<code>() -> ViewContent</code>；起止行：414-419；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartYAxis.AxisMarks.AxisValueLabel.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；非数值不显示；状态 标签触发
功能与设计目的：显示数值及单位
输入参数：无
返回值与错误：ViewContent；非数值不显示；无抛出
实现流程：格式化 number 并追加 metric.unit
调用关系：Charts AxisValueLabel
状态与副作用：绘制时
并发及生命周期：单位 W/V/A/Wh/mAh
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 number、metric；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-chartplotstyle-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@chartplotstyle#closure#closure($0)#callsite#.chartPlotStyle</code>
完整签名：<code>(ChartPlotContent) -> ChartPlotContent</code>；起止行：423-423；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.chartPlotStyle[1]；捕获值：返回修饰后的 plot；输入输出及状态变化：plot：ChartPlotContent；结果 plot.clipped()；状态 Charts 构建 plot
功能与设计目的：裁切绘图区
输入参数：plot：ChartPlotContent
返回值与错误：plot.clipped()；无抛出
实现流程：调用 clipped()
调用关系：Charts chartPlotStyle callback
状态与副作用：布局时
并发及生命周期：不改数据
边界条件：O(1)
算法及性能：R-10
需求及验证证据：无 UI 测试；无；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-overlay-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@overlay#closure#closure()#callsite#.overlay</code>
完整签名：<code>() -> ViewContent</code>；起止行：425-429；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.overlay.content[1]；捕获值：无；输入输出及状态变化：无；结果 有点时无覆盖；空时 ViewContent；状态 overlay 构建
功能与设计目的：在没有报告点时显示空态
输入参数：无
返回值与错误：有点时无覆盖；空时 ViewContent；无抛出
实现流程：调用 ports.contains(where:)
调用关系：SwiftUI overlay；含标准库 contains
状态与副作用：points 更新后
并发及生命周期：只检查四端口
边界条件：O(4)
算法及性能：R-10
需求及验证证据：无 UI 测试；捕获 ports；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-overlay-closure-if-ports-contains-where-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@overlay.closure@if-ports-contains-where#closure#closure($0)#callsite#if !ports.contains(where:</code>
完整签名：<code>(CaptureReportPort) -> Bool</code>；起止行：426-426；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：Chart.overlay.ports.contains.points[1]；捕获值：无；输入输出及状态变化：port：CaptureReportPort；结果 Bool；状态 contains 执行
功能与设计目的：判断该端口 points 是否非空
输入参数：port：CaptureReportPort
返回值与错误：Bool；无抛出
实现流程：检查 !points.isEmpty
调用关系：Swift contains
状态与副作用：同步短路
并发及生命周期：最多四项
边界条件：O(4)
算法及性能：R-10
需求及验证证据：无 UI 测试；无；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8#closure#closure()#callsite#VStack(alignment: .leading, spacing: 8)</code>
完整签名：<code>() -> ViewContent</code>；起止行：430-482；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.statistics.content[1]；捕获值：清选区按钮改变状态；输入输出及状态变化：无；结果 ViewContent；状态 构建统计区
功能与设计目的：组合逐口 totals 和区间文字
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：标题→逐口统计→选区日期
调用关系：SwiftUI VStack；后代调 CaptureReportPort.totals
状态与副作用：view 更新
并发及生命周期：whole record 与部分 range 使用不同统计来源
边界条件：O(四端口 totals)
算法及性能：R-11
需求及验证证据：无报告 UI 测试；捕获 ports、reportRange、selectedRange；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-hstack-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@hstack#closure#closure()#callsite#HStack</code>
完整签名：<code>() -> ViewContent</code>；起止行：431-438；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.statistics.heading.HStack.content[1]；捕获值：按钮清 selectedRange；输入输出及状态变化：无；结果 ViewContent；状态 构建/点击
功能与设计目的：显示时段统计标题及可选清除按钮
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：按选区状态确定标题和 Button
调用关系：SwiftUI HStack
状态与副作用：渲染/点击
并发及生命周期：只操作选区
边界条件：O(1)
算法及性能：R-11
需求及验证证据：关联采集图表需求；无该闭包的直接 XCTest；本轮未运行窗口验证。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-hstack-closure-button-select-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@hstack.closure@button-select#closure#closure()#callsite#Button("清除选区") { select</code>
完整签名：<code>() -> Void</code>；起止行：436-436；访问级别：继承 internal
父实现体：<code>CapturePortReportView.body</code>；语法位置/触发条件：用户点击“清除选区”按钮
功能与设计目的：清除报告图表中当前选中的时间范围
输入参数：无；捕获 selectedRange 绑定
返回值与错误：无返回值；不抛出错误
实现流程：将 selectedRange 设为 nil，SwiftUI 随状态变化重新计算选区统计与图表标记
调用关系：由 SwiftUI Button 事件回调动态触发；直接写 selectedRange
状态与副作用：只修改本地视图选区状态；不写采集归档、不发送 BLE 命令
并发及生命周期：用户事件回调同步执行；由 SwiftUI 管理绑定生命周期
边界条件：选区已为空时再次触发仍保持 nil
算法及性能：O(1) 状态赋值
需求及验证证据：对应报告区间选择交互；本轮未运行窗口交互验证。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports#closure#closure(port)#callsite#ForEach(ports)</code>
完整签名：<code>(CaptureReportPort) -> ViewContent</code>；起止行：439-477；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：VStack.statistics.ForEach.port.content[1]；捕获值：reportRange；输入 port：CaptureReportPort，输出 ViewContent；不修改状态
功能与设计目的：计算并呈现单口报告时段值
输入参数：port：CaptureReportPort
返回值与错误：ViewContent；无抛出
实现流程：totals(in: reportRange)→显示 Wh/mAh、peak W、active seconds、未保留/观测秒、共享状态
调用关系：SwiftUI ForEach；调用 src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:)#func#(in range: ClosedRange<Date>) -> CaptureReportTotals
状态与副作用：每口重算
并发及生命周期：缺样本时显示统计未知，不用未保留区间造值
边界条件：成本依 pieces 和 retained samples
算法及性能：R-11
需求及验证证据：当前测试清单未列出该视图闭包的直接断言；本轮未运行 XCTest。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-hstack-alignment-firsttextbaseline-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline#closure#closure()#callsite#HStack(alignment: .firstTextBaseline)</code>
完整签名：<code>() -> ViewContent</code>；起止行：441-476；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ForEach.port.HStack.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 渲染时
功能与设计目的：布局端口名及 totals 信息
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：端口标识→按 totals 条件分支
调用关系：SwiftUI HStack
状态与副作用：每口构建
并发及生命周期：无历史读数/共用/截断分支分开
边界条件：O(1) 分支
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 port、totals；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-hstack-alignment-firsttextbaseline-closure-hstack-spacing-6-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline.closure@hstack-spacing-6#closure#closure()#callsite#HStack(spacing: 6)</code>
完整签名：<code>() -> ViewContent</code>；起止行：442-445；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ForEach.port.name.HStack.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 渲染时
功能与设计目的：绘制端口颜色和名称
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：Circle→PortData.portName
调用关系：SwiftUI HStack
状态与副作用：行渲染
并发及生命周期：port 1...4
边界条件：O(1)
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 port；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-vstack-alignment-leading-spacing-18-closure-vstack-alignment-leading-spacing-8-closure-foreach-ports-closure-hstack-alignment-firsttextbaseline-closure-vstack-alignment-trailing-spacing-2-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@scrollview.closure@vstack-alignment-leading-spacing-18.closure@vstack-alignment-leading-spacing-8.closure@foreach-ports.closure@hstack-alignment-firsttextbaseline.closure@vstack-alignment-trailing-spacing-2#closure#closure()#callsite#VStack(alignment: .trailing, spacing: 2)</code>
完整签名：<code>() -> ViewContent</code>；起止行：448-469；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：ForEach.port.totals.VStack.content[1]；捕获值：无；输入输出及状态变化：无；结果 ViewContent；状态 渲染时
功能与设计目的：按统计覆盖显示数字或未知与说明
输入参数：无
返回值与错误：ViewContent；无抛出
实现流程：可用样本/观测时显示 totals；否则标未知；追加未保留/观测/共享提示
调用关系：SwiftUI VStack
状态与副作用：行渲染时
并发及生命周期：不为未保留采样生成估值
边界条件：O(1) 展示判断
算法及性能：R-11
需求及验证证据：无 UI 测试；捕获 totals；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-onchange-of-metric-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@onchange-of-metric#closure#closure()#callsite#.onChange(of: metric)</code>
完整签名：<code>(CaptureReportMetric, CaptureReportMetric) -> Void</code>；起止行：486-486；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：onChange.metric[1]；捕获值：更新 @ViewState；输入输出及状态变化：old/new：指标；结果 Void；状态 Picker 变更时
功能与设计目的：指标变化后清除选区
输入参数：old/new：指标
返回值与错误：Void；无抛出
实现流程：selectedRange=nil
调用关系：SwiftUI onChange callback
状态与副作用：metric 改变时
并发及生命周期：不修改数据模型
边界条件：O(1)
算法及性能：R-10、R-11
需求及验证证据：无 UI 测试；捕获 selectedRange；验证未运行。

<a id="sym-capturetraceview-captureportreportview-body-closure-sheet-item-samplerecord-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body.closure@sheet-item-samplerecord#closure#closure(record)#callsite#.sheet(item: $sampleRecord)</code>
完整签名：<code>(CaptureResult) -> ViewContent</code>；起止行：487-489；访问级别：继承 internal
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.body#accessor(get)#() -> some View</code>；语法位置/触发条件：sheet.sampleRecord[1]；捕获值：呈现 sheet；输入输出及状态变化：record：CaptureResult；结果 CaptureResultView content；状态 item 变化时触发
功能与设计目的：为选中端口记录生成明细 sheet
输入参数：record：CaptureResult
返回值与错误：CaptureResultView content；无抛出
实现流程：构造 CaptureResultView(result:) 并设 min size 620×540
调用关系：SwiftUI sheet(item:) dynamic callback；初始化为编译器合成
状态与副作用：sampleRecord 非 nil 时触发
并发及生命周期：单记录 samples
边界条件：O(1) 构造
算法及性能：R-11
需求及验证证据：无 UI sheet 测试；record 输入；验证未运行。

<a id="sym-capturetraceview-captureportreportview-exportcsv-method-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV()#method#private func exportCSV()</code>
完整签名：<code>() -> Void</code>；起止行：494-526；访问级别：private
功能与设计目的：导出所有输入记录的保留样本为四口 CSV
输入参数：无
返回值与错误：面板取消无变化；成功写 exportedPath、清 exportError；异常清路径并记 localizedDescription；不向外抛错；无抛出
实现流程：按 portIndex 排序→逐条调用 csvText→删表头/空行→加端口列→BOM 与 CRLF→目录或 NSSavePanel→atomic 写
调用关系：body 导出按钮闭包；被调 src/macos/Sources/CuktechCore/History/CaptureResult.csvText()#func#() -> String
状态与副作用：创建目录（指定目录时）、显示面板、写文件、更新 @ViewState
并发及生命周期：点击后同步执行；导出状态随报告 view
边界条件：不按时间 window/metric/selection 裁切，仅含保留点
算法及性能：O(r log r+n) CPU，O(CSV大小) 内存
需求及验证证据：R-11；CaptureTests.testCsvExport 覆盖 Core CSV 字符串；不测四口合并/文件写入；未运行；验证未运行。

<a id="sym-capturetraceview-captureportreportview-exportcsv-closure-for-record-in-records-sorted-by-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV().closure@for-record-in-records-sorted-by#closure#closure($0, $1)#callsite#for record in records.sorted(by:</code>
完整签名：<code>(CaptureResult, CaptureResult) -> Bool</code>；起止行：497-497；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV()#func#() -> Void</code>；语法位置/触发条件：records.sorted.portIndex[1]；捕获值：无；输入输出及状态变化：lhs/rhs：CaptureResult；结果 lhs.portIndex < rhs.portIndex；状态 排序期间触发
功能与设计目的：按端口号对记录排序
输入参数：lhs/rhs：CaptureResult
返回值与错误：lhs.portIndex < rhs.portIndex；无抛出
实现流程：比较 portIndex
调用关系：Swift 标准库 sorted comparator
状态与副作用：导出同步排序
并发及生命周期：相同端口顺序未指定
边界条件：O(r log r)
算法及性能：R-11
需求及验证证据：无四口 CSV 测试；无；验证未运行。

<a id="sym-capturetraceview-captureportreportview-exportcsv-closure-filter-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV().closure@filter#closure#closure($0)#callsite#.filter</code>
完整签名：<code>(String) -> Bool</code>；起止行：500-500；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV()#func#() -> Void</code>；语法位置/触发条件：csvLines.filter.nonempty[1]；捕获值：无；输入输出及状态变化：line：一行字符串；结果 line 非空时保留；状态 逐行执行
功能与设计目的：去掉逐记录 CSV 尾部空行
输入参数：line：一行字符串
返回值与错误：line 非空时保留；无抛出
实现流程：检查 isEmpty
调用关系：Swift 标准库 filter
状态与副作用：导出同步遍历
并发及生命周期：仅丢空串
边界条件：O(m)
算法及性能：R-11
需求及验证证据：CaptureTests.testCsvExport 间接支持 CRLF 拆分；未运行；无；验证未运行。

<a id="sym-capturetraceview-captureportreportview-exportcsv-closure-filter-0-isempty-map-closure-sig1"></a>
Symbol_ID: <code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV().closure@filter-0-isempty-map#closure#closure($0)#callsite#.filter { !$0.isEmpty }.map</code>
完整签名：<code>(String) -> String</code>；起止行：500-500；访问级别：继承 private
父实现体：<code>src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.exportCSV()#func#() -> Void</code>；语法位置/触发条件：csvLines.map.prefixPort[1]；捕获值：创建新行字符串；输入输出及状态变化：line：单记录 CSV 行；结果 portName + 逗号 + line；状态 逐行执行
功能与设计目的：为数据行前置端口名
输入参数：line：单记录 CSV 行
返回值与错误：portName + 逗号 + line；无抛出
实现流程：字符串拼接
调用关系：Swift 标准库 map
状态与副作用：导出同步遍历
并发及生命周期：不转义/改写原 CSV 字段
边界条件：O(m) 加总字符串大小
算法及性能：R-11
需求及验证证据：无四口 CSV 测试；捕获 port；line 输入；验证未运行。
