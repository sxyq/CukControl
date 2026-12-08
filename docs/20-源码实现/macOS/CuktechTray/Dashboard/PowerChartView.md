# PowerChartView.swift 实现说明

源码：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89。
图表读取 PanelModel.chartProjection() 的窗口投影；时间轴、端口轨迹、悬停采样与投影缓存清理均由本文件实现。

## 普通实现体

<a id="sym-powerchartview-livemetric-unit-getter-sig1"></a>
### <code>LiveMetric.unit</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#LiveMetric.unit#getter#var unit: String { get }
完整签名：var unit: String { get }；起止行：7–7；访问级别：private；所属类型：LiveMetric。
功能与设计目的：返回当前指标的显示单位。
输入参数：无；读取 self。
返回值与错误：String；固定映射 W、V、A、Wh、mAh。
实现流程：按 LiveMetric case 穷举返回对应单位。 源码定位 L7–L7：<code>var unit: String { switch self { case .power: "W"; case .voltage: "V"; case .current: "A"; case .energy: "Wh"; case .charge: "mAh" } }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步只读，跟随 LiveMetric 值使用。
边界条件：枚举五个 case 均有显式分支。
算法及性能：O(1)，无额外分配。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-livemetric-index-getter-sig1"></a>
### <code>LiveMetric.index</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#LiveMetric.index#getter#var index: Int { get }
完整签名：var index: Int { get }；起止行：8–8；访问级别：private；所属类型：LiveMetric。
功能与设计目的：将图表指标映射到 projection.readings 的 0...4 维度。
输入参数：无；读取 self。
返回值与错误：Int；功率、电压、电流、能量、电量依次为 0...4。
实现流程：按 case 返回固定索引。 源码定位 L8–L8：<code>var index: Int { switch self { case .power: 0; case .voltage: 1; case .current: 2; case .energy: 3; case .charge: 4 } }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步只读。
边界条件：仅支持 LiveMetric 声明的五个 case。
算法及性能：O(1)，无额外分配。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-nearestsampleindex-function-sig1"></a>
### <code>nearestSampleIndex</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex#function#func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?
完整签名：func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?；起止行：12–25；访问级别：internal；所属类型：-。
功能与设计目的：在有序或无序采样序列中找时间最近的样本下标。
输入参数：samples：样本数组；time：目标时间；at：时间提取闭包；isOrdered：是否已排序，默认 true。
返回值与错误：Int?；空数组返回 nil；相同距离时保留较小下标；不抛错。
实现流程：空数组立即 nil；无序时以 indices.min 全扫距离；有序时 lower-bound 二分，再比较边界相邻两个样本。 源码定位 L12–L25：<code>func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int? { ⟶ guard !samples.isEmpty else { return nil }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex.closure@return-samples-indices-min#closure#closure($0, $1)#callsite#return samples.indices.min</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：同步调用 at；不改变 samples。
并发及生命周期：同步执行；at 闭包在本调用内执行，不保存。
边界条件：目标落在首尾之外时取边界样本；排序正确性由 isOrdered 参数调用方负责。
算法及性能：有序 O(log n)，无序 O(n)；额外空间 O(1)，无序 min 比较重复计算 at。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-poweraxis-init-maximum-initializer-sig1"></a>
### <code>PowerAxis.init(maximum:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#initializer#init(maximum: Double)
完整签名：init(maximum: Double)；起止行：30–36；访问级别：internal；所属类型：PowerAxis。
功能与设计目的：依据最大读数建立非负纵轴上限及易读刻度。
输入参数：maximum：当前可见端口最大读数。
返回值与错误：初始化 PowerAxis.upper 与 ticks；不抛错。
实现流程：以 12% 余量计算 raw/3；按 10 的数量级从 1、2、2.5、5、10 选刻度步长；ceil 得上限；stride 生成刻度。 源码定位 L30–L36：<code>init(maximum: Double) { ⟶ let raw = max(0.1, maximum * 1.12) / 3</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:).closure@let-step-1-0-2-2-5-5-10-first#closure#closure($0)#callsite#let step = [1.0, 2, 2.5, 5, 10].first</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:).closure@ticks-stride-from-0-0-through-upper-step-0-01-by-step-map#closure#closure($0)#callsite#ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：只初始化值类型字段并新建 ticks 数组。
并发及生命周期：同步构造。
边界条件：maximum 小于零时仍使用至少 0.1 的刻度区间；固定步长集合保证 first 有候选。
算法及性能：选择步长 O(1)；生成 k 个 ticks 为 O(k)，分配 O(k) Double 数组。
需求及验证证据：需求编号：R-10；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-shownports-getter-sig1"></a>
### <code>PowerChartView.shownPorts</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts#getter#private var shownPorts: [Int] { get }
完整签名：private var shownPorts: [Int] { get }；起止行：52–56；访问级别：private；所属类型：PowerChartView。
功能与设计目的：按焦点端口、合并历史与用户可见集合确定实际绘制的端口序列。
输入参数：无参数；读取 focusedPort、hasSharedHistory、availablePorts、visiblePorts。
返回值与错误：[Int]；返回 availablePorts 的原有顺序子集。
实现流程：焦点端口映射为 0 基索引；共享历史且焦点≥3 时显示索引 2、3；visiblePorts 优先，否则使用初始集合；按 availablePorts 过滤。 源码定位 L52–L56：<code>private var shownPorts: [Int] { ⟶ let initial = focusedPort.map { $0 >= 3 && hasSharedHistory ? [2, 3] : [$0 - 1] } ?? availablePorts</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts.closure@let-initial-focusedport-map#closure#closure($0)#callsite#let initial = focusedPort.map</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts.closure@return-availableports-filter#closure#closure($0)#callsite#return availablePorts.filter</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无；新建结果数组。
并发及生命周期：SwiftUI 计算属性同步求值。
边界条件：visiblePorts 可为空集合；focusedPort 无值时从 availablePorts 开始。
算法及性能：O(p)，输出 O(p)；当前端口数固定为四。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-points-getter-sig1"></a>
### <code>PowerChartView.points</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.points#getter#private var points: [PowerPoint] { get }
完整签名：private var points: [PowerPoint] { get }；起止行：57–57；访问级别：private；所属类型：PowerChartView。
功能与设计目的：暴露 projection 中供选时游标使用的跨端口 PowerPoint 序列。
输入参数：无；读取 projection。
返回值与错误：[PowerPoint]。
实现流程：直接返回 projection.points。 源码定位 L57–L57：<code>private var points: [PowerPoint] { projection.points }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步只读。
边界条件：有效期随 PowerChartView 初始化时取得的 projection。
算法及性能：O(1)，不复制数组。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-tracks-getter-sig1"></a>
### <code>PowerChartView.tracks</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.tracks#getter#private var tracks: [[PowerChartReading]] { get }
完整签名：private var tracks: [[PowerChartReading]] { get }；起止行：58–58；访问级别：private；所属类型：PowerChartView。
功能与设计目的：取当前指标在四端口上的投影读数轨迹。
输入参数：无；读取 metric.index 与 projection.readings。
返回值与错误：[[PowerChartReading]]。
实现流程：返回 projection.readings[metric.index]。 源码定位 L58–L58：<code>private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步只读；指标改变后 SwiftUI 重新求值。
边界条件：index 来自 LiveMetric 固定 0...4 映射。
算法及性能：O(1)，不复制数组。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-hassharedhistory-getter-sig1"></a>
### <code>PowerChartView.hasSharedHistory</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.hasSharedHistory#getter#private var hasSharedHistory: Bool { get }
完整签名：private var hasSharedHistory: Bool { get }；起止行：59–59；访问级别：private；所属类型：PowerChartView。
功能与设计目的：暴露 projection 的共享历史标记，供端口焦点逻辑使用。
输入参数：无；读取 projection。
返回值与错误：Bool。
实现流程：直接返回 projection.hasSharedHistory。 源码定位 L59–L59：<code>private var hasSharedHistory: Bool { projection.hasSharedHistory }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步只读。
边界条件：由投影来源决定。
算法及性能：O(1)。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-axis-getter-sig1"></a>
### <code>PowerChartView.axis</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.axis#getter#private var axis: PowerAxis { get }
完整签名：private var axis: PowerAxis { get }；起止行：60–62；访问级别：private；所属类型：PowerChartView。
功能与设计目的：按当前显示端口及指标的最大值计算图表 Y 轴。
输入参数：无；读取 shownPorts、metric、projection.maxima。
返回值与错误：PowerAxis。
实现流程：对 shownPorts 归约取 maxima[metric.index][port] 最大值，并初始化 PowerAxis。 源码定位 L60–L62：<code>private var axis: PowerAxis { ⟶ PowerAxis(maximum: shownPorts.reduce(0) { max($0, projection.maxima[metric.index][$1]) })</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.axis.closure@poweraxis-maximum-shownports-reduce-0#closure#closure($0, $1)#callsite#PowerAxis(maximum: shownPorts.reduce(0)</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：新建 PowerAxis 与刻度数组；不修改投影。
并发及生命周期：同步计算。
边界条件：shownPorts 为空时 maximum 为 0，PowerAxis 使用最小刻度。
算法及性能：O(p+k)，k 为刻度数量；构造 ticks 数组。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-initializer-sig1"></a>
### <code>PowerChartView.init(model:compact:focusedPort:onSelectPort:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })
完整签名：init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })；起止行：68–88；访问级别：internal；所属类型：PowerChartView。
功能与设计目的：绑定 PanelModel，冻结本次窗口投影及图表坐标时间映射。
输入参数：model：PanelModel；compact：紧凑布局；focusedPort：初始焦点；onSelectPort：端口选择回调。
返回值与错误：初始化 PowerChartView；不抛错。
实现流程：建立 ObservedObject；读取 chartSeconds、connected 和 model.chartProjection；按每轨相邻时间检查排序；保存 now 与 wallClockOffset；构造端口索引和名称。 源码定位 L68–L88：<code>init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, ⟶ onSelectPort: @escaping (Int?) -> Void = { _ in }) {</code>
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map#closure#closure($0)#callsite#portNames = (1...4).map</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map#closure#closure(metric)#callsite#readingOrder = projection.readings.map</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：读取并保留 projection 快照、排序布尔表及端口名称；不修改 PanelModel。
并发及生命周期：同步初始化；回调由调用方持有，实例随 SwiftUI 子视图生命周期。
边界条件：投影值在本实例中固定；chartSeconds 改变时 SwiftUI 根据状态重建/更新。
算法及性能：轨迹排序扫描 O(total samples)，端口名 O(4)，分配排序表/名称表。
需求及验证证据：需求编号：R-10；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-selected-getter-sig1"></a>
### <code>PowerChartView.selected</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected#getter#private var selected: PowerPoint? { get }
完整签名：private var selected: PowerPoint? { get }；起止行：90–92；访问级别：private；所属类型：PowerChartView。
功能与设计目的：根据 selectedTime 找出最接近的总采样点。
输入参数：无；读取 selectedTime、points。
返回值与错误：PowerPoint?；selectedTime 为空或 points 为空时 nil。
实现流程：对 selectedTime 执行 flatMap，再用 nearestSampleIndex 在有序 points 中找 t 最近点。 源码定位 L90–L92：<code>private var selected: PowerPoint? { ⟶ selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map { points[$0] } }</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap#closure#closure(time)#callsite#selectedTime.flatMap</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at#closure#closure($0)#callsite#selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-0-t-map#closure#closure($0)#callsite#selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步随视图状态重算。
边界条件：selectedTime 落在采样边界外时取首/末样本。
算法及性能：O(log n)，无序？nearestSampleIndex 默认按有序处理；不分配新数组。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-selectedreading-port-method-sig1"></a>
### <code>PowerChartView.selectedReading(port:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selectedReading(port:)#method#private func selectedReading(port: Int) -> PowerChartReading?
完整签名：private func selectedReading(port: Int) -> PowerChartReading?；起止行：94–101；访问级别：private；所属类型：PowerChartView。
功能与设计目的：把总采样游标精确关联到当前指标/端口的读数点。
输入参数：port：0 基端口索引。
返回值与错误：PowerChartReading?；无选中点、端口缺测、轨迹无点或最近时间不完全相等时 nil。
实现流程：先检查 selected 与 at(port)；取得该端口实际采样时间；在当前 tracks[port] 中查最近点并要求时间严格相等。 源码定位 L94–L101：<code>private func selectedReading(port: Int) -> PowerChartReading? { ⟶ guard let selected, selected.at(port) >= 0 else { return nil }</code>
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selectedReading(port:).closure@guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at#closure#closure($0)#callsite#guard let index = nearestSampleIndex(tracks[port], to: measuredTime, at:</code>；框架动态调用：未发现独立框架动态回调点。
状态与副作用：无。
并发及生命周期：同步只读；在图表标注求值时调用。
边界条件：port 及 readingOrder 下标由 0...3 的 shownPorts/availablePorts 约束；缺测不插值。
算法及性能：二分排序轨迹 O(log k)，否则线性 O(k)；不分配集合。
需求及验证证据：需求编号：R-10；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-body-getter-sig1"></a>
### <code>PowerChartView.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：103–126；访问级别：internal；所属类型：PowerChartView。
功能与设计目的：组装指标切换、端口图例、趋势图、选区清除，并清理投影缓存。
输入参数：compact、focusedPort、model、视图状态与环境 reduceMotion。
返回值与错误：some View；无抛错。
实现流程：非 compact 时显示 metricButton 和 legendButton；显示 plot；有 selectedRange 时显示清除按钮；focusedPort 变化清 visiblePorts；seconds 变化清 range/time；onDisappear 清 projection cache。 源码定位 L103–L126：<code>var body: some View { ⟶ VStack(alignment: .leading, spacing: 12) {</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@onchange-of-focusedport#closure#closure()#callsite#.onChange(of: focusedPort)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@onchange-of-seconds#closure#closure()#callsite#.onChange(of: seconds)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@ondisappear#closure#closure()#callsite#.onDisappear</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:)#method#private func metricButton(_ item: LiveMetric) -> some View</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：图例按钮回调、@ViewState 变化；消失时调用 model.clearChartProjection。
并发及生命周期：SwiftUI View.body 动态求值；modifier 回调由 SwiftUI 生命周期和状态变化触发。
边界条件：compact 隐藏指标与图例；投影缓存清除时机为视图消失。
算法及性能：视图节点 O(p+metric count)，曲线点绘制由 plot 数据规模决定。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-metricbutton-method-sig1"></a>
### <code>PowerChartView.metricButton(_:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:)#method#private func metricButton(_ item: LiveMetric) -> some View
完整签名：private func metricButton(_ item: LiveMetric) -> some View；起止行：128–135；访问级别：private；所属类型：PowerChartView。
功能与设计目的：生成单个指标切换按钮。
输入参数：item：LiveMetric。
返回值与错误：some View；无抛错。
实现流程：按钮 action 更新 metric 并清空 selectedRange；标签按 metric 状态绘制高亮。 源码定位 L128–L135：<code>private func metricButton(_ item: LiveMetric) -> some View { ⟶ Button { metric = item; selectedRange = nil } label: {</code>
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:).closure@button-metric-item-selectedrange-nil-label#closure#closure()#callsite#Button { metric = item</code>; <code>selectedRange = nil } label:</code>；框架动态调用：由 PowerChartView.body 的结果构建器调用；按钮 action 在用户激活时触发。
状态与副作用：点击时写 metric 与 selectedRange。
并发及生命周期：SwiftUI 构建标签；按钮 action 在用户激活时调用。
边界条件：不清空 selectedTime；其余交互由 body 的 onChange 管理。
算法及性能：O(1) 视图构建。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-legendbutton-port-color-method-sig1"></a>
### <code>PowerChartView.legendButton(_:port:color:)</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View
完整签名：private func legendButton(_ title: String, port: Int?, color: Color) -> some View；起止行：137–162；访问级别：private；所属类型：PowerChartView。
功能与设计目的：生成单端口或全端口图例，并切换曲线显示集合。
输入参数：title、可选 1 基 port、color。
返回值与错误：some View；无抛错。
实现流程：计算 enabled；端口按钮切换 0 基 visiblePorts；“全部”重置集合并调用 onSelectPort(nil)；构建选中图标与无障碍标签。 源码定位 L137–L162：<code>private func legendButton(_ title: String, port: Int?, color: Color) -> some View { ⟶ let enabled = port.map { shownPorts.contains($0 - 1) } ?? (shownPorts.count == availablePorts.count)</code>
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@label#closure#closure()#callsite#} label:</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map#closure#closure($0)#callsite#let enabled = port.map</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@return-button#closure#closure()#callsite#return Button</code>；框架动态调用：由 PowerChartView.body 的结果构建器调用；按钮 action 在用户激活时触发。
状态与副作用：点击时写 visiblePorts；全端口分支调用 onSelectPort。
并发及生命周期：SwiftUI 构建控件；action 由用户点击触发。
边界条件：逐个关闭后允许空集合，plot 显示空状态；port 参数使用 1 基显示编号。
算法及性能：O(p) 构建当前图例，集合复制/切换 O(p)，p≤4。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-powerchartview-plot-getter-sig1"></a>
### <code>PowerChartView.plot</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }
完整签名：private var plot: some View { get }；起止行：164–290；访问级别：private；所属类型：PowerChartView。
功能与设计目的：生成 Charts 绘图、轴、游标标注、连续悬停选择及无数据提示。
输入参数：无显式参数；读取 selected、selectedRange、shownPorts、tracks、axis、now、connected 等。
返回值与错误：some View/Chart；无抛错。
实现流程：构造选区 RectangleMark；按端口/采样绘 AreaMark 与 LineMark；必要时绘新样本点和选中 RuleMark/标注；设置坐标轴/网格；overlay 将鼠标位置映射到最近真实样本；无读数时显示提示。 源码定位 L164–L290：<code>private var plot: some View { ⟶ let shownPorts = shownPorts</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay#closure#closure(proxy)#callsite#.chartOverlay</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartplotstyle#closure#closure($0)#callsite#.chartPlotStyle</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis#closure#closure()#callsite#.chartXAxis</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis#closure#closure()#callsite#.chartYAxis</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxislabel#closure#closure()#callsite#.chartYAxisLabel</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@let-hasreadings-shownports-contains#closure#closure($0)#callsite#let hasReadings = shownPorts.contains</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@overlay#closure#closure()#callsite#.overlay</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selectedReading(port:)#method#private func selectedReading(port: Int) -> PowerChartReading?</code>；框架动态调用：由 PowerChartView.body 的 Chart 子视图构建调用；SwiftUI/Charts 绘制及 hover 修饰器由框架动态调度。
状态与副作用：连续悬停更新 selectedTime；Charts 绘制只读 projection。
并发及生命周期：Chart/GeometryReader/hover 由 SwiftUI 与 Charts 动态执行。
边界条件：无选区时显示新样本点；compact 隐藏选择标注/最新点；缺读数时隐藏坐标轴。
算法及性能：视图生成及绘制随显示采样点 O(n)，悬停最近点在有序序列上 O(log n)；图元内存随绘图数据增长。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
<a id="sym-powerchartview-freshsampledot-body-getter-sig1"></a>
### <code>FreshSampleDot.body</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body#getter#var body: some View { get }
完整签名：var body: some View { get }；起止行：299–305；访问级别：private；所属类型：FreshSampleDot。
功能与设计目的：展示仅用于新功率采样点的短暂淡入圆点。
输入参数：color；读取 appeared 与 reduceMotion。
返回值与错误：some View。
实现流程：绘制 5×5 圆点；onAppear 通过 withAnimation 将 appeared 置 true。 源码定位 L299–L305：<code>var body: some View { ⟶ Circle().fill(color).frame(width: 5, height: 5)</code>
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body.closure@onappear#closure#closure()#callsite#.onAppear</code>；框架动态调用：SwiftUI View.body 协议动态调用；视图更新时触发。
状态与副作用：生命周期回调写 appeared。
并发及生命周期：SwiftUI body 重算；onAppear 在视图出现时调用。
边界条件：reduceMotion 时不加 easeOut 动画。
算法及性能：O(1) 绘制；无数据集合分配。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。

## 闭包实现体
<a id="sym-powerchartview-nearestsampleindex-closure-return-samples-indices-min-closure-sig1"></a>
### <code>nearestSampleIndex.closure@return-samples-indices-min</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex.closure@return-samples-indices-min#closure#closure($0, $1)#callsite#return samples.indices.min
完整签名：closure($0, $1)；起止行：15–15；访问级别：internal；所属类型/上下文：nearestSampleIndex。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：$0, $1；捕获值见条目末尾。
返回值与错误：Bool 谓词/比较结果。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 nearestSampleIndex.closure@return-samples-indices-min 调用点按源码执行；L15–L15：<code>return samples.indices.min { abs(at(samples[$0]) - time) < abs(at(samples[$1]) - time) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex#function#func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：nearestSampleIndex；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#nearestSampleIndex#function#func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int?。
语法位置：nearestSampleIndex.closure@return-samples-indices-min；源码定位 L15–L15。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：samples、time、at。
输入、输出与状态变化：输入 $0, $1；返回 Bool 谓词/比较结果。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-poweraxis-init-maximum-closure-let-step-1-0-2-2-5-5-10-first-closure-sig1"></a>
### <code>PowerAxis.init(maximum:).closure@let-step-1-0-2-2-5-5-10-first</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:).closure@let-step-1-0-2-2-5-5-10-first#closure#closure($0)#callsite#let step = [1.0, 2, 2.5, 5, 10].first
完整签名：closure($0)；起止行：33–33；访问级别：internal；所属类型/上下文：PowerAxis.init(maximum:)。
功能与设计目的：在固定优选刻度集合中选择不小于 raw 的第一档步长。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerAxis.init(maximum:).closure@let-step-1-0-2-2-5-5-10-first 调用点按源码执行；L33–L33：<code>let step = [1.0, 2, 2.5, 5, 10].first { $0 * magnitude >= raw }! * magnitude</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#initializer#init(maximum: Double)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 调用点动态执行者未单独确认。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerAxis.init(maximum:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#initializer#init(maximum: Double)。
语法位置：PowerAxis.init(maximum:).closure@let-step-1-0-2-2-5-5-10-first；源码定位 L33–L33。
触发条件：SwiftUI/Charts 调用点动态执行者未单独确认；这是源码调用语义。
捕获值：raw、magnitude。
输入、输出与状态变化：输入 $0；返回 调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-poweraxis-init-maximum-closure-ticks-stride-from-0-0-through-upper-step-0-01-by-step-map-closure-sig1"></a>
### <code>PowerAxis.init(maximum:).closure@ticks-stride-from-0-0-through-upper-step-0-01-by-step-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:).closure@ticks-stride-from-0-0-through-upper-step-0-01-by-step-map#closure#closure($0)#callsite#ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map
完整签名：closure($0)；起止行：35–35；访问级别：internal；所属类型/上下文：PowerAxis.init(maximum:)。
功能与设计目的：将从零到 upper 的步进值映射为纵轴刻度数组。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerAxis.init(maximum:).closure@ticks-stride-from-0-0-through-upper-step-0-01-by-step-map 调用点按源码执行；L35–L35：<code>ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map { $0 }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#initializer#init(maximum: Double)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerAxis.init(maximum:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerAxis.init(maximum:)#initializer#init(maximum: Double)。
语法位置：PowerAxis.init(maximum:).closure@ticks-stride-from-0-0-through-upper-step-0-01-by-step-map；源码定位 L35–L35。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：step。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。
<a id="sym-powerchartview-powerchartview-plot-closure-chartyaxislabel-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartyaxislabel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxislabel#closure#closure()#callsite#.chartYAxisLabel
完整签名：closure()；起止行：284–286；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartyaxislabel 调用点按源码执行；L284–L286：<code>.chartYAxisLabel { ⟶ Text(metric.unit).font(Theme.small) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@chartyaxislabel；源码定位 L284–L286。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-freshsampledot-body-closure-onappear-closure-sig1"></a>
### <code>FreshSampleDot.body.closure@onappear</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body.closure@onappear#closure#closure()#callsite#.onAppear
完整签名：closure()；起止行：302–304；访问级别：private；所属类型/上下文：FreshSampleDot.body。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 FreshSampleDot.body.closure@onappear 调用点按源码执行；L302–L304：<code>.onAppear { ⟶ withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { appeared = true } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body.closure@onappear.closure@withanimation-reducemotion-nil-easeout-duration-0-18#closure#closure()#callsite#withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18))</code>；框架动态调用：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行。
状态与副作用：onAppear 时经 withAnimation 写 appeared=true。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：FreshSampleDot.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body#getter#var body: some View { get }。
语法位置：FreshSampleDot.body.closure@onappear；源码定位 L302–L304。
触发条件：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行；这是源码调用语义。
捕获值：self.appeared。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：onAppear 时经 withAnimation 写 appeared=true。。

<a id="sym-powerchartview-freshsampledot-body-closure-onappear-closure-withanimation-reducemotion-nil-easeout-duration-0-18-closure-sig1"></a>
### <code>FreshSampleDot.body.closure@onappear.closure@withanimation-reducemotion-nil-easeout-duration-0-18</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body.closure@onappear.closure@withanimation-reducemotion-nil-easeout-duration-0-18#closure#closure()#callsite#withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18))
完整签名：closure()；起止行：303–303；访问级别：private；所属类型/上下文：FreshSampleDot.body.closure@onappear。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 FreshSampleDot.body.closure@onappear.closure@withanimation-reducemotion-nil-easeout-duration-0-18 调用点按源码执行；L303–L303：<code>withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { appeared = true }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body.closure@onappear#closure#closure()#callsite#.onAppear</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI withAnimation；父事件修改状态时执行。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：FreshSampleDot.body.closure@onappear；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#FreshSampleDot.body.closure@onappear#closure#closure()#callsite#.onAppear。
语法位置：FreshSampleDot.body.closure@onappear.closure@withanimation-reducemotion-nil-easeout-duration-0-18；源码定位 L303–L303。
触发条件：SwiftUI withAnimation；父事件修改状态时执行；这是源码调用语义。
捕获值：self.appeared。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。
<a id="sym-powerchartview-powerchartview-plot-closure-chartoverlay-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartoverlay</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay#closure#closure(proxy)#callsite#.chartOverlay
完整签名：closure(proxy)；起止行：260–275；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：将悬停位置转换为时间并选中最近真实采样点。
输入参数：索引参数：proxy；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartoverlay 调用点按源码执行；L260–L275：<code>.chartOverlay { proxy in ⟶ GeometryReader { geometry in ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let frame = proxy.plotFrame, geometry[frame].contains(location),；if selectedTime != sampleTime { selectedTime = sampleTime }
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@chartoverlay；源码定位 L260–L275。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 proxy；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartoverlay-closure-geometryreader-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartoverlay.closure@geometryreader</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader
完整签名：closure(geometry)；起止行：261–274；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartoverlay。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：geometry；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartoverlay.closure@geometryreader 调用点按源码执行；L261–L274：<code>GeometryReader { geometry in ⟶ Color.clear.contentShape(Rectangle()).onContinuousHover { phase in ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay#closure#closure(proxy)#callsite#.chartOverlay</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover#closure#closure(phase)#callsite#Color.clear.contentShape(Rectangle()).onContinuousHover</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let frame = proxy.plotFrame, geometry[frame].contains(location),；if selectedTime != sampleTime { selectedTime = sampleTime }
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartoverlay；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay#closure#closure(proxy)#callsite#.chartOverlay。
语法位置：PowerChartView.plot.closure@chartoverlay.closure@geometryreader；源码定位 L261–L274。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：proxy。
输入、输出与状态变化：输入 geometry；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartoverlay-closure-geometryreader-closure-color-clear-contentshape-rectangle-oncontinuoushover-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover#closure#closure(phase)#callsite#Color.clear.contentShape(Rectangle()).onContinuousHover
完整签名：closure(phase)；起止行：262–273；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartoverlay.closure@geometryreader。
功能与设计目的：将悬停位置转换为时间并选中最近真实采样点。
输入参数：索引参数：phase；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover 调用点按源码执行；L262–L273：<code>Color.clear.contentShape(Rectangle()).onContinuousHover { phase in ⟶ switch phase { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover.closure@let-index-nearestsampleindex-points-to-time-at#closure#closure($0)#callsite#let index = nearestSampleIndex(points, to: time, at:</code>；框架动态调用：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行。
状态与副作用：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：if let frame = proxy.plotFrame, geometry[frame].contains(location),；if selectedTime != sampleTime { selectedTime = sampleTime }
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartoverlay.closure@geometryreader；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader#closure#closure(geometry)#callsite#GeometryReader。
语法位置：PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover；源码定位 L262–L273。
触发条件：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行；这是源码调用语义。
捕获值：proxy、geometry。
输入、输出与状态变化：输入 phase；返回 Void；交互状态变化通过副作用表达。；状态变化：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartoverlay-closure-geometryreader-closure-color-clear-contentshape-rectangle-oncontinuoushover-closure-let-index-nearestsampleindex-points-to-time-at-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover.closure@let-index-nearestsampleindex-points-to-time-at</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover.closure@let-index-nearestsampleindex-points-to-time-at#closure#closure($0)#callsite#let index = nearestSampleIndex(points, to: time, at:
完整签名：closure($0)；起止行：267–267；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover。
功能与设计目的：比较候选样本与目标时间的距离，供最近点索引算法选择样本。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover.closure@let-index-nearestsampleindex-points-to-time-at 调用点按源码执行；L267–L267：<code>let index = nearestSampleIndex(points, to: time, at: { $0.t }) {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover#closure#closure(phase)#callsite#Color.clear.contentShape(Rectangle()).onContinuousHover</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 调用点动态执行者未单独确认。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover#closure#closure(phase)#callsite#Color.clear.contentShape(Rectangle()).onContinuousHover。
语法位置：PowerChartView.plot.closure@chartoverlay.closure@geometryreader.closure@color-clear-contentshape-rectangle-oncontinuoushover.closure@let-index-nearestsampleindex-points-to-time-at；源码定位 L267–L267。
触发条件：SwiftUI/Charts 调用点动态执行者未单独确认；这是源码调用语义。
捕获值：time。
输入、输出与状态变化：输入 $0；返回 调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-plot-closure-overlay-closure-sig1"></a>
### <code>PowerChartView.plot.closure@overlay</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@overlay#closure#closure()#callsite#.overlay
完整签名：closure()；起止行：276–283；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：在无有效读数时构建空状态覆盖层。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@overlay 调用点按源码执行；L276–L283：<code>.overlay { ⟶ if !hasReadings { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@overlay.closure@vstack-spacing-8#closure#closure()#callsite#VStack(spacing: 8)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if !hasReadings {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@overlay；源码定位 L276–L283。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、hasReadings、frame。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-overlay-closure-vstack-spacing-8-closure-sig1"></a>
### <code>PowerChartView.plot.closure@overlay.closure@vstack-spacing-8</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@overlay.closure@vstack-spacing-8#closure#closure()#callsite#VStack(spacing: 8)
完整签名：closure()；起止行：278–281；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@overlay。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@overlay.closure@vstack-spacing-8 调用点按源码执行；L278–L281：<code>VStack(spacing: 8) { ⟶ Image(systemName: "waveform.path").font(Theme.large) ⟶ Text(shownPorts.isEmpty ? "选择上方端口显示曲线" : connected ? "等待\(metric.rawValue)采样" : "连接后显示曲线").font(Theme.small) ⟶ }.foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@overlay#closure#closure()#callsite#.overlay</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@overlay；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@overlay#closure#closure()#callsite#.overlay。
语法位置：PowerChartView.plot.closure@overlay.closure@vstack-spacing-8；源码定位 L278–L281。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、frame。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。
<a id="sym-powerchartview-powerchartview-plot-closure-chartyaxis-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartyaxis</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis#closure#closure()#callsite#.chartYAxis
完整签名：closure()；起止行：234–245；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartyaxis 调用点按源码执行；L234–L245：<code>.chartYAxis { ⟶ AxisMarks(position: .leading, values: axis.ticks) { value in ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks#closure#closure(value)#callsite#AxisMarks(position: .leading, values: axis.ticks)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let watts = value.as(Double.self) {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@chartyaxis；源码定位 L234–L245。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：axis。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartyaxis-closure-axismarks-position-leading-values-axis-ticks-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks#closure#closure(value)#callsite#AxisMarks(position: .leading, values: axis.ticks)
完整签名：closure(value)；起止行：235–244；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartyaxis。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：value；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks 调用点按源码执行；L235–L244：<code>AxisMarks(position: .leading, values: axis.ticks) { value in ⟶ AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4])) ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis#closure#closure()#callsite#.chartYAxis</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let watts = value.as(Double.self) {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartyaxis；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis#closure#closure()#callsite#.chartYAxis。
语法位置：PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks；源码定位 L235–L244。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：axis。
输入、输出与状态变化：输入 value；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartyaxis-closure-axismarks-position-leading-values-axis-ticks-closure-axisvaluelabel-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks.closure@axisvaluelabel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel
完整签名：closure()；起止行：238–243；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks.closure@axisvaluelabel 调用点按源码执行；L238–L243：<code>AxisValueLabel { ⟶ if let watts = value.as(Double.self) { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks#closure#closure(value)#callsite#AxisMarks(position: .leading, values: axis.ticks)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let watts = value.as(Double.self) {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks#closure#closure(value)#callsite#AxisMarks(position: .leading, values: axis.ticks)。
语法位置：PowerChartView.plot.closure@chartyaxis.closure@axismarks-position-leading-values-axis-ticks.closure@axisvaluelabel；源码定位 L238–L243。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：value。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartxaxis-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartxaxis</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis#closure#closure()#callsite#.chartXAxis
完整签名：closure()；起止行：246–255；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartxaxis 调用点按源码执行；L246–L255：<code>.chartXAxis { ⟶ AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5)) { value in ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5#closure#closure(value)#callsite#AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5))</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let time = value.as(Double.self) {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@chartxaxis；源码定位 L246–L255。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartxaxis-closure-axismarks-values-automatic-desiredcount-compact-3-5-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5#closure#closure(value)#callsite#AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5))
完整签名：closure(value)；起止行：247–254；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartxaxis。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：value；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5 调用点按源码执行；L247–L254：<code>AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5)) { value in ⟶ AxisValueLabel { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis#closure#closure()#callsite#.chartXAxis</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let time = value.as(Double.self) {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartxaxis；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis#closure#closure()#callsite#.chartXAxis。
语法位置：PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5；源码定位 L247–L254。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 value；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartxaxis-closure-axismarks-values-automatic-desiredcount-compact-3-5-closure-axisvaluelabel-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5.closure@axisvaluelabel</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5.closure@axisvaluelabel#closure#closure()#callsite#AxisValueLabel
完整签名：closure()；起止行：248–253；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5.closure@axisvaluelabel 调用点按源码执行；L248–L253：<code>AxisValueLabel { ⟶ if let time = value.as(Double.self) { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5#closure#closure(value)#callsite#AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5))</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let time = value.as(Double.self) {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5#closure#closure(value)#callsite#AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5))。
语法位置：PowerChartView.plot.closure@chartxaxis.closure@axismarks-values-automatic-desiredcount-compact-3-5.closure@axisvaluelabel；源码定位 L248–L253。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：value。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。
<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart#closure#closure()#callsite#.annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart)))
完整签名：closure()；起止行：209–222；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart 调用点按源码执行；L209–L222：<code>.annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) { ⟶ VStack(alignment: .leading, spacing: 4) { ⟶ … ⟶ .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 9)) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart。
语法位置：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart；源码定位 L209–L222。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、selected。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-vstack-alignment-leading-spacing-4-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)
完整签名：closure()；起止行：210–220；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4 调用点按源码执行；L210–L220：<code>VStack(alignment: .leading, spacing: 4) { ⟶ Text(Date(timeIntervalSince1970: wallClockOffset + selected.t), format: .dateTime.hour().minute().second()) ⟶ … ⟶ } ⟶ }.font(Theme.small.monospacedDigit()).padding(9)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart#closure#closure()#callsite#.annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart)))</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart#closure#closure()#callsite#.annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart)))。
语法位置：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4；源码定位 L210–L220。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、selected。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-vstack-alignment-leading-spacing-4-closure-foreach-shownports-id-self-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)
完整签名：closure(port)；起止行：212–219；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：port；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self 调用点按源码执行；L212–L219：<code>ForEach(shownPorts, id: \.self) { port in ⟶ let reading = selectedReading(port: port) ⟶ … ⟶ .foregroundStyle(Theme.portColors[port]).fontWeight(.semibold) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self.closure@text-name-reading-map#closure#closure($0)#callsite#Text(name + " " + (reading.map</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4#closure#closure()#callsite#VStack(alignment: .leading, spacing: 4)。
语法位置：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self；源码定位 L212–L219。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、selected。
输入、输出与状态变化：输入 port；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart-closure-vstack-alignment-leading-spacing-4-closure-foreach-shownports-id-self-closure-text-name-reading-map-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self.closure@text-name-reading-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self.closure@text-name-reading-map#closure#closure($0)#callsite#Text(name + " " + (reading.map
完整签名：closure($0)；起止行：215–217；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self.closure@text-name-reading-map 调用点按源码执行；L215–L217：<code>Text(name + "  " + (reading.map { ⟶ $0.value.formatted(.number.precision(.fractionLength(0...3))) + " " + metric.unit ⟶ } ?? "缺测"))</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)。
语法位置：PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart.closure@vstack-alignment-leading-spacing-4.closure@foreach-shownports-id-self.closure@text-name-reading-map；源码定位 L215–L217。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：reading、name。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-foreach-shownports-id-self-closure-sig3"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#3
完整签名：closure(port)；起止行：223–228；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：port；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self 调用点按源码执行；L223–L228：<code>ForEach(shownPorts, id: \.self) { port in ⟶ if let reading = selectedReading(port: port) { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let reading = selectedReading(port: port) {
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart。
语法位置：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self；源码定位 L223–L228。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、time。
输入、输出与状态变化：输入 port；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-chartplotstyle-closure-sig1"></a>
### <code>PowerChartView.plot.closure@chartplotstyle</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@chartplotstyle#closure#closure($0)#callsite#.chartPlotStyle
完整签名：closure($0)；起止行：233–233；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：设置绘图区的裁切闭包。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@chartplotstyle 调用点按源码执行；L233–L233：<code>.chartPlotStyle { $0.clipped() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@chartplotstyle；源码定位 L233–L233。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 $0；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。
<a id="sym-powerchartview-powerchartview-plot-closure-let-hasreadings-shownports-contains-closure-sig1"></a>
### <code>PowerChartView.plot.closure@let-hasreadings-shownports-contains</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@let-hasreadings-shownports-contains#closure#closure($0)#callsite#let hasReadings = shownPorts.contains
完整签名：closure($0)；起止行：168–168；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：Bool 谓词/比较结果。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@let-hasreadings-shownports-contains 调用点按源码执行；L168–L168：<code>let hasReadings = shownPorts.contains { !tracks[$0].isEmpty }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 调用点动态执行者未单独确认。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@let-hasreadings-shownports-contains；源码定位 L168–L168。
触发条件：SwiftUI/Charts 调用点动态执行者未单独确认；这是源码调用语义。
捕获值：shownPorts、tracks。
输入、输出与状态变化：输入 $0；返回 Bool 谓词/比较结果。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart
完整签名：closure()；起止行：169–230；访问级别：private；所属类型/上下文：PowerChartView.plot。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart 调用点按源码执行；L169–L230：<code>return Chart { ⟶ if let selectedRange { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@annotation-position-top-spacing-6-overflowresolution-init-x-fit-to-chart-y-fit-to-chart#closure#closure()#callsite#.annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart)))</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#2</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#3</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if let selectedRange {；if shownPorts.count == 1 && metric != .energy && metric != .charge {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot#getter#private var plot: some View { get }。
语法位置：PowerChartView.plot.closure@return-chart；源码定位 L169–L230。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、tracks、axis。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-foreach-shownports-id-self-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)
完整签名：closure(port)；起止行：176–192；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：port；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self 调用点按源码执行；L176–L192：<code>ForEach(shownPorts, id: \.self) { port in ⟶ ForEach(tracks[port]) { point in ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@foreach-tracks-port#closure#closure(point)#callsite#ForEach(tracks[port])</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if shownPorts.count == 1 && metric != .energy && metric != .charge {
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart。
语法位置：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self；源码定位 L176–L192。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、tracks、time。
输入、输出与状态变化：输入 port；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-foreach-shownports-id-self-closure-foreach-tracks-port-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@foreach-tracks-port</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@foreach-tracks-port#closure#closure(point)#callsite#ForEach(tracks[port])
完整签名：closure(point)；起止行：177–191；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：point；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@foreach-tracks-port 调用点按源码执行；L177–L191：<code>ForEach(tracks[port]) { point in ⟶ if shownPorts.count == 1 && metric != .energy && metric != .charge { ⟶ … ⟶ .interpolationMethod(.monotone) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if shownPorts.count == 1 && metric != .energy && metric != .charge {
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#3。
语法位置：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@foreach-tracks-port；源码定位 L177–L191。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、tracks、time、port。
输入、输出与状态变化：输入 point；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-foreach-shownports-id-self-closure-sig2"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#2
完整签名：closure(port)；起止行：194–203；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：port；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self 调用点按源码执行；L194–L203：<code>ForEach(shownPorts, id: \.self) { port in ⟶ if last.at(port) >= 0 { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@symbol#closure#closure()#callsite#.symbol</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if last.at(port) >= 0 {
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart#closure#closure()#callsite#return Chart。
语法位置：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self；源码定位 L194–L203。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：shownPorts、last。
输入、输出与状态变化：输入 port；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-plot-closure-return-chart-closure-foreach-shownports-id-self-closure-symbol-closure-sig1"></a>
### <code>PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@symbol</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@symbol#closure#closure()#callsite#.symbol
完整签名：closure()；起止行：198–201；访问级别：private；所属类型/上下文：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self。
功能与设计目的：为最新功率点构建 FreshSampleDot 符号视图。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@symbol 调用点按源码执行；L198–L201：<code>.symbol { ⟶ FreshSampleDot(color: Theme.portColors[port]) ⟶ .id("\(port):\(time)") ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#2</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self#closure#closure(port)#callsite#ForEach(shownPorts, id: \.self)#occurrence#3。
语法位置：PowerChartView.plot.closure@return-chart.closure@foreach-shownports-id-self.closure@symbol；源码定位 L198–L201。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：time、port。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。
<a id="sym-powerchartview-powerchartview-metricbutton-closure-button-closure-sig1"></a>
### <code>PowerChartView.metricButton(_:).closure@button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:).closure@button#closure#closure()#callsite#Button
完整签名：closure()；起止行：129–129；访问级别：internal；所属类型/上下文：PowerChartView。
功能与设计目的：构建图表按钮标签或处理该按钮的 ViewState 动作。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.metricButton(_:).closure@button 调用点按源码执行；L129–L129：<code>Button { metric = item; selectedRange = nil } label: {</code>。
调用关系：直接调用者 Symbol_ID：未知（CSV 未记录）；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action/label；点击或构建标签时执行。
状态与副作用：控件点击时写入 metric 或 selectedRange。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.metricButton(_:)；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:)#method#private func metricButton(_ item: LiveMetric) -> some View</code>。
语法位置：PowerChartView.metricButton(_:).closure@button；源码定位 L129–L129。
触发条件：SwiftUI Button action/label；点击或构建标签时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：控件点击时写入 metric 或 selectedRange。。

<a id="sym-powerchartview-powerchartview-metricbutton-closure-button-metric-item-selectedrange-nil-label-closure-sig1"></a>
### <code>PowerChartView.metricButton(_:).closure@button-metric-item-selectedrange-nil-label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:).closure@button-metric-item-selectedrange-nil-label#closure#closure()#callsite#Button { metric = item; selectedRange = nil } label:
完整签名：closure()；起止行：129–134；访问级别：private；所属类型/上下文：PowerChartView.metricButton(_:)。
功能与设计目的：构建图表按钮标签或处理该按钮的 ViewState 动作。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.metricButton(_:).closure@button-metric-item-selectedrange-nil-label 调用点按源码执行；L129–L134：<code>Button { metric = item; selectedRange = nil } label: { ⟶ Text(item.rawValue).font(Theme.small.weight(.medium)) ⟶ … ⟶ .overlay(Capsule().stroke(metric == item ? Color.accentColor.opacity(0.25) : .clear, lineWidth: 1)) ⟶ }.buttonStyle(.plain)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:)#method#private func metricButton(_ item: LiveMetric) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action/label；点击或构建标签时执行。
状态与副作用：控件点击时写入 metric 或 selectedRange。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.metricButton(_:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.metricButton(_:)#method#private func metricButton(_ item: LiveMetric) -> some View。
语法位置：PowerChartView.metricButton(_:).closure@button-metric-item-selectedrange-nil-label；源码定位 L129–L134。
触发条件：SwiftUI Button action/label；点击或构建标签时执行；这是源码调用语义。
捕获值：item。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：控件点击时写入 metric 或 selectedRange。。

<a id="sym-powerchartview-powerchartview-legendbutton-port-color-closure-let-enabled-port-map-closure-sig1"></a>
### <code>PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map#closure#closure($0)#callsite#let enabled = port.map
完整签名：closure($0)；起止行：138–138；访问级别：private；所属类型/上下文：PowerChartView.legendButton(_:port:color:)。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map 调用点按源码执行；L138–L138：<code>let enabled = port.map { shownPorts.contains($0 - 1) } ?? (shownPorts.count == availablePorts.count)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.legendButton(_:port:color:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View。
语法位置：PowerChartView.legendButton(_:port:color:).closure@let-enabled-port-map；源码定位 L138–L138。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：port。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-legendbutton-port-color-closure-return-button-closure-sig1"></a>
### <code>PowerChartView.legendButton(_:port:color:).closure@return-button</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@return-button#closure#closure()#callsite#return Button
完整签名：closure()；起止行：139–148；访问级别：private；所属类型/上下文：PowerChartView.legendButton(_:port:color:)。
功能与设计目的：构建图表按钮标签或处理该按钮的 ViewState 动作。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.legendButton(_:port:color:).closure@return-button 调用点按源码执行；L139–L148：<code>return Button { ⟶ if let port { ⟶ … ⟶ } ⟶ } label: {</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action/label；点击或构建标签时执行。
状态与副作用：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：if let port {；if !visible.insert(port - 1).inserted { visible.remove(port - 1) }
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.legendButton(_:port:color:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View。
语法位置：PowerChartView.legendButton(_:port:color:).closure@return-button；源码定位 L139–L148。
触发条件：SwiftUI Button action/label；点击或构建标签时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。。

<a id="sym-powerchartview-powerchartview-legendbutton-port-color-closure-label-closure-sig1"></a>
### <code>PowerChartView.legendButton(_:port:color:).closure@label</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@label#closure#closure()#callsite#} label:
完整签名：closure()；起止行：148–159；访问级别：private；所属类型/上下文：PowerChartView.legendButton(_:port:color:)。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.legendButton(_:port:color:).closure@label 调用点按源码执行；L148–L159：<code>} label: { ⟶ HStack(spacing: 5) { ⟶ … ⟶ .overlay(Capsule().stroke(enabled ? color.opacity(0.22) : .clear, lineWidth: 1)) ⟶ }.buttonStyle(.plain)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@label.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)</code>；框架动态调用：SwiftUI/Charts 调用点动态执行者未单独确认。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：if port != nil {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.legendButton(_:port:color:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:)#method#private func legendButton(_ title: String, port: Int?, color: Color) -> some View。
语法位置：PowerChartView.legendButton(_:port:color:).closure@label；源码定位 L148–L159。
触发条件：SwiftUI/Charts 调用点动态执行者未单独确认；这是源码调用语义。
捕获值：enabled、port、title、color。
输入、输出与状态变化：输入 无显式参数；返回 调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-legendbutton-port-color-closure-label-closure-hstack-spacing-5-closure-sig1"></a>
### <code>PowerChartView.legendButton(_:port:color:).closure@label.closure@hstack-spacing-5</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@label.closure@hstack-spacing-5#closure#closure()#callsite#HStack(spacing: 5)
完整签名：closure()；起止行：149–155；访问级别：private；所属类型/上下文：PowerChartView.legendButton(_:port:color:).closure@label。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.legendButton(_:port:color:).closure@label.closure@hstack-spacing-5 调用点按源码执行；L149–L155：<code>HStack(spacing: 5) { ⟶ if port != nil { ⟶ … ⟶ Text(title).font(Theme.small.weight(.medium)) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@label#closure#closure()#callsite#} label:</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if port != nil {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.legendButton(_:port:color:).closure@label；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.legendButton(_:port:color:).closure@label#closure#closure()#callsite#} label:。
语法位置：PowerChartView.legendButton(_:port:color:).closure@label.closure@hstack-spacing-5；源码定位 L149–L155。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：enabled、port、title、color。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。
<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-spacing-4-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)
完整签名：closure()；起止行：111–116；访问级别：internal；所属类型/上下文：PowerChartView.body.closure@vstack-alignment-leading-spacing-12。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4 调用点按源码执行；L111–L116：<code>HStack(spacing: 4) { ⟶ legendButton("全部", port: nil, color: .secondary) ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4.closure@foreach-availableports-id-self#closure#closure(port)#callsite#ForEach(availablePorts, id: \.self)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body.closure@vstack-alignment-leading-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4；源码定位 L111–L116。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-hstack-spacing-4-closure-foreach-availableports-id-self-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4.closure@foreach-availableports-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4.closure@foreach-availableports-id-self#closure#closure(port)#callsite#ForEach(availablePorts, id: \.self)
完整签名：closure(port)；起止行：113–115；访问级别：internal；所属类型/上下文：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：port；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4.closure@foreach-availableports-id-self 调用点按源码执行；L113–L115：<code>ForEach(availablePorts, id: \.self) { port in ⟶ legendButton(portNames[port], port: port + 1, color: Theme.portColors[port]) ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4.closure@foreach-availableports-id-self；源码定位 L113–L115。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 port；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-button-select-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@button-select</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@button-select#closure#closure()#callsite#Button("清除选区") { select
完整签名：closure()；起止行：120–120；访问级别：internal；所属类型/上下文：PowerChartView.body.closure@vstack-alignment-leading-spacing-12。
功能与设计目的：构建图表按钮标签或处理该按钮的 ViewState 动作。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@button-select 调用点按源码执行；L120–L120：<code>Button("清除选区") { selectedRange = nil }.buttonStyle(.plain)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI Button action/label；点击或构建标签时执行。
状态与副作用：控件点击时写入 metric 或 selectedRange。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body.closure@vstack-alignment-leading-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@button-select；源码定位 L120–L120。
触发条件：SwiftUI Button action/label；点击或构建标签时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：控件点击时写入 metric 或 selectedRange。。

<a id="sym-powerchartview-powerchartview-body-closure-onchange-of-focusedport-closure-sig1"></a>
### <code>PowerChartView.body.closure@onchange-of-focusedport</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@onchange-of-focusedport#closure#closure()#callsite#.onChange(of: focusedPort)
完整签名：closure()；起止行：123–123；访问级别：internal；所属类型/上下文：PowerChartView.body。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@onchange-of-focusedport 调用点按源码执行；L123–L123：<code>.onChange(of: focusedPort) { _, _ in visiblePorts = nil }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行。
状态与副作用：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }。
语法位置：PowerChartView.body.closure@onchange-of-focusedport；源码定位 L123–L123。
触发条件：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。。

<a id="sym-powerchartview-powerchartview-body-closure-onchange-of-seconds-closure-sig1"></a>
### <code>PowerChartView.body.closure@onchange-of-seconds</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@onchange-of-seconds#closure#closure()#callsite#.onChange(of: seconds)
完整签名：closure()；起止行：124–124；访问级别：internal；所属类型/上下文：PowerChartView.body。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Void；交互状态变化通过副作用表达。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@onchange-of-seconds 调用点按源码执行；L124–L124：<code>.onChange(of: seconds) { _, _ in selectedRange = nil; selectedTime = nil }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行。
状态与副作用：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }。
语法位置：PowerChartView.body.closure@onchange-of-seconds；源码定位 L124–L124。
触发条件：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Void；交互状态变化通过副作用表达。；状态变化：写入 PowerChartView 的 ViewState；具体字段由源码语句确定。。

<a id="sym-powerchartview-powerchartview-body-closure-ondisappear-closure-sig1"></a>
### <code>PowerChartView.body.closure@ondisappear</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@ondisappear#closure#closure()#callsite#.onDisappear
完整签名：closure()；起止行：125–125；访问级别：internal；所属类型/上下文：PowerChartView.body。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@ondisappear 调用点按源码执行；L125–L125：<code>.onDisappear { model.clearChartProjection() }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }。
语法位置：PowerChartView.body.closure@ondisappear；源码定位 L125–L125。
触发条件：SwiftUI 生命周期/状态/悬停修饰器；对应事件时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。
<a id="sym-powerchartview-powerchartview-selected-closure-selectedtime-flatmap-closure-selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-0-t-map-closure-sig1"></a>
### <code>PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-0-t-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-0-t-map#closure#closure($0)#callsite#selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map
完整签名：closure($0)；起止行：91–91；访问级别：private；所属类型/上下文：PowerChartView.selected。
功能与设计目的：比较候选样本与目标时间的距离，供最近点索引算法选择样本。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-0-t-map 调用点按源码执行；L91–L91：<code>selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map { points[$0] } }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected#getter#private var selected: PowerPoint? { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.selected.closure@selectedtime-flatmap；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap#closure#closure(time)#callsite#selectedTime.flatMap</code>。
语法位置：PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-0-t-map；源码定位 L91–L91。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-selectedreading-port-closure-guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at-closure-sig1"></a>
### <code>PowerChartView.selectedReading(port:).closure@guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selectedReading(port:).closure@guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at#closure#closure($0)#callsite#guard let index = nearestSampleIndex(tracks[port], to: measuredTime, at:
完整签名：closure($0)；起止行：97–97；访问级别：private；所属类型/上下文：PowerChartView.selectedReading(port:)。
功能与设计目的：比较候选样本与目标时间的距离，供最近点索引算法选择样本。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.selectedReading(port:).closure@guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at 调用点按源码执行；L97–L97：<code>guard let index = nearestSampleIndex(tracks[port], to: measuredTime, at: { $0.time },</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selectedReading(port:)#method#private func selectedReading(port: Int) -> PowerChartReading?</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 调用点动态执行者未单独确认。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：guard let index = nearestSampleIndex(tracks[port], to: measuredTime, at: { $0.time },
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.selectedReading(port:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selectedReading(port:)#method#private func selectedReading(port: Int) -> PowerChartReading?。
语法位置：PowerChartView.selectedReading(port:).closure@guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at；源码定位 L97–L97。
触发条件：SwiftUI/Charts 调用点动态执行者未单独确认；这是源码调用语义。
捕获值：measuredTime、port。
输入、输出与状态变化：输入 $0；返回 调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)
完整签名：closure()；起止行：104–122；访问级别：internal；所属类型/上下文：PowerChartView.body。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12 调用点按源码执行；L104–L122：<code>VStack(alignment: .leading, spacing: 12) { ⟶ if !compact { ⟶ … ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@button-select#closure#closure()#callsite#Button("清除选区") { select</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>; <code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal#closure#closure()#callsite#ScrollView(.horizontal)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：if !compact {；if !compact, selectedRange != nil {
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body#getter#var body: some View { get }。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12；源码定位 L104–L122。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-scrollview-horizontal-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal#closure#closure()#callsite#ScrollView(.horizontal)
完整签名：closure()；起止行：106–110；访问级别：internal；所属类型/上下文：PowerChartView.body.closure@vstack-alignment-leading-spacing-12。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal 调用点按源码执行；L106–L110：<code>ScrollView(.horizontal) { ⟶ HStack(spacing: 4) { ⟶ ForEach(LiveMetric.allCases, id: \.self) { item in metricButton(item) } ⟶ } ⟶ }.scrollIndicators(.hidden)</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>；框架动态调用：SwiftUI/Charts 调用点动态执行者未单独确认。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body.closure@vstack-alignment-leading-spacing-12；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12#closure#closure()#callsite#VStack(alignment: .leading, spacing: 12)。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal；源码定位 L106–L110。
触发条件：SwiftUI/Charts 调用点动态执行者未单独确认；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 调用点上下文推断的闭包返回类型；CSV签名未给出显式返回类型。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-scrollview-horizontal-closure-hstack-spacing-4-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)
完整签名：closure()；起止行：107–109；访问级别：internal；所属类型/上下文：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：无显式参数；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4 调用点按源码执行；L107–L109：<code>HStack(spacing: 4) { ⟶ ForEach(LiveMetric.allCases, id: \.self) { item in metricButton(item) } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal#closure#closure()#callsite#ScrollView(.horizontal)</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4.closure@foreach-livemetric-allcases-id-self#closure#closure(item)#callsite#ForEach(LiveMetric.allCases, id: \.self)</code>；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal#closure#closure()#callsite#ScrollView(.horizontal)。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4；源码定位 L107–L109。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 无显式参数；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-scrollview-horizontal-closure-hstack-spacing-4-closure-foreach-livemetric-allcases-id-self-closure-sig1"></a>
### <code>PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4.closure@foreach-livemetric-allcases-id-self</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4.closure@foreach-livemetric-allcases-id-self#closure#closure(item)#callsite#ForEach(LiveMetric.allCases, id: \.self)
完整签名：closure(item)；起止行：108–108；访问级别：internal；所属类型/上下文：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4。
功能与设计目的：为每个可见端口、指标或采样构建对应图表/图例项。
输入参数：索引参数：item；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4.closure@foreach-livemetric-allcases-id-self 调用点按源码执行；L108–L108：<code>ForEach(LiveMetric.allCases, id: \.self) { item in metricButton(item) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4#closure#closure()#callsite#HStack(spacing: 4)。
语法位置：PowerChartView.body.closure@vstack-alignment-leading-spacing-12.closure@scrollview-horizontal.closure@hstack-spacing-4.closure@foreach-livemetric-allcases-id-self；源码定位 L108–L108。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 item；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。

<a id="sym-powerchartview-powerchartview-shownports-closure-let-initial-focusedport-map-closure-sig1"></a>
### <code>PowerChartView.shownPorts.closure@let-initial-focusedport-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts.closure@let-initial-focusedport-map#closure#closure($0)#callsite#let initial = focusedPort.map
完整签名：closure($0)；起止行：53–53；访问级别：private；所属类型/上下文：PowerChartView.shownPorts。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.shownPorts.closure@let-initial-focusedport-map 调用点按源码执行；L53–L53：<code>let initial = focusedPort.map { $0 >= 3 && hasSharedHistory ? [2, 3] : [$0 - 1] } ?? availablePorts</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts#getter#private var shownPorts: [Int] { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.shownPorts；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts#getter#private var shownPorts: [Int] { get }。
语法位置：PowerChartView.shownPorts.closure@let-initial-focusedport-map；源码定位 L53–L53。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-shownports-closure-return-availableports-filter-closure-sig1"></a>
### <code>PowerChartView.shownPorts.closure@return-availableports-filter</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts.closure@return-availableports-filter#closure#closure($0)#callsite#return availablePorts.filter
完整签名：closure($0)；起止行：55–55；访问级别：private；所属类型/上下文：PowerChartView.shownPorts。
功能与设计目的：构建 PowerChartView 图表中的局部 Charts/SwiftUI 内容。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：Bool 谓词/比较结果。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.shownPorts.closure@return-availableports-filter 调用点按源码执行；L55–L55：<code>return availablePorts.filter { selected.contains($0) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts#getter#private var shownPorts: [Int] { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.shownPorts；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.shownPorts#getter#private var shownPorts: [Int] { get }。
语法位置：PowerChartView.shownPorts.closure@return-availableports-filter；源码定位 L55–L55。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：selected。
输入、输出与状态变化：输入 $0；返回 Bool 谓词/比较结果。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-axis-closure-poweraxis-maximum-shownports-reduce-0-closure-sig1"></a>
### <code>PowerChartView.axis.closure@poweraxis-maximum-shownports-reduce-0</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.axis.closure@poweraxis-maximum-shownports-reduce-0#closure#closure($0, $1)#callsite#PowerAxis(maximum: shownPorts.reduce(0)
完整签名：closure($0, $1)；起止行：61–61；访问级别：private；所属类型/上下文：PowerChartView.axis。
功能与设计目的：构建图表注释或坐标轴元素。
输入参数：索引参数：$0, $1；捕获值见条目末尾。
返回值与错误：Charts/SwiftUI 内容类型由结果构建器上下文推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.axis.closure@poweraxis-maximum-shownports-reduce-0 调用点按源码执行；L61–L61：<code>PowerAxis(maximum: shownPorts.reduce(0) { max($0, projection.maxima[metric.index][$1]) })</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.axis#getter#private var axis: PowerAxis { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：SwiftUI/Charts 结果构建器；父视图求值时执行。
状态与副作用：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。
并发及生命周期：父视图/Chart 求值时同步执行；未声明 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：每次调用按源码执行固定步骤；SwiftUI/Charts 资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.axis；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.axis#getter#private var axis: PowerAxis { get }。
语法位置：PowerChartView.axis.closure@poweraxis-maximum-shownports-reduce-0；源码定位 L61–L61。
触发条件：SwiftUI/Charts 结果构建器；父视图求值时执行；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 $0, $1；返回 Charts/SwiftUI 内容类型由结果构建器上下文推断。；状态变化：仅构造 SwiftUI/Charts 内容，不直接改变模型或视图状态。。
<a id="sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-readingorder-projection-readings-map-closure-sig1"></a>
### <code>PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map#closure#closure(metric)#callsite#readingOrder = projection.readings.map
完整签名：closure(metric)；起止行：79–83；访问级别：internal；所属类型/上下文：PowerChartView.init(model:compact:focusedPort:onSelectPort:)。
功能与设计目的：比较每轨相邻采样时间，记录轨迹是否非降序。
输入参数：索引参数：metric；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map 调用点按源码执行；L79–L83：<code>readingOrder = projection.readings.map { metric in ⟶ metric.map { track in ⟶ zip(track, track.dropFirst()).allSatisfy { pair in pair.0.time <= pair.1.time } ⟶ } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map#closure#closure(track)#callsite#metric.map</code>；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.init(model:compact:focusedPort:onSelectPort:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })。
语法位置：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map；源码定位 L79–L83。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：projection。
输入、输出与状态变化：输入 metric；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-readingorder-projection-readings-map-closure-metric-map-closure-sig1"></a>
### <code>PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map#closure#closure(track)#callsite#metric.map
完整签名：closure(track)；起止行：80–82；访问级别：internal；所属类型/上下文：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map。
功能与设计目的：比较每轨相邻采样时间，记录轨迹是否非降序。
输入参数：索引参数：track；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map 调用点按源码执行；L80–L82：<code>metric.map { track in ⟶ zip(track, track.dropFirst()).allSatisfy { pair in pair.0.time <= pair.1.time } ⟶ }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map#closure#closure(metric)#callsite#readingOrder = projection.readings.map</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map.closure@zip-track-track-dropfirst-allsatisfy#closure#closure(pair)#callsite#zip(track, track.dropFirst()).allSatisfy</code>；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map#closure#closure(metric)#callsite#readingOrder = projection.readings.map。
语法位置：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map；源码定位 L80–L82。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：metric。
输入、输出与状态变化：输入 track；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-readingorder-projection-readings-map-closure-metric-map-closure-zip-track-track-dropfirst-allsatisfy-closure-sig1"></a>
### <code>PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map.closure@zip-track-track-dropfirst-allsatisfy</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map.closure@zip-track-track-dropfirst-allsatisfy#closure#closure(pair)#callsite#zip(track, track.dropFirst()).allSatisfy
完整签名：closure(pair)；起止行：81–81；访问级别：internal；所属类型/上下文：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map。
功能与设计目的：比较每轨相邻采样时间，记录轨迹是否非降序。
输入参数：索引参数：pair；捕获值见条目末尾。
返回值与错误：Bool 谓词/比较结果。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map.closure@zip-track-track-dropfirst-allsatisfy 调用点按源码执行；L81–L81：<code>zip(track, track.dropFirst()).allSatisfy { pair in pair.0.time <= pair.1.time }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map#closure#closure(track)#callsite#metric.map</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map#closure#closure(track)#callsite#metric.map。
语法位置：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map.closure@metric-map.closure@zip-track-track-dropfirst-allsatisfy；源码定位 L81–L81。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：track。
输入、输出与状态变化：输入 pair；返回 Bool 谓词/比较结果。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-portnames-1-4-map-closure-sig1"></a>
### <code>PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map#closure#closure($0)#callsite#portNames = (1...4).map
完整签名：closure($0)；起止行：87–87；访问级别：internal；所属类型/上下文：PowerChartView.init(model:compact:focusedPort:onSelectPort:)。
功能与设计目的：把端口编号转换为显示名称。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map 调用点按源码执行；L87–L87：<code>portNames = (1...4).map { PortData.portName($0) }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })</code>；直接被调者 Symbol_ID：<code>src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String</code>；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.init(model:compact:focusedPort:onSelectPort:)；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.init(model:compact:focusedPort:onSelectPort:)#initializer#init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })。
语法位置：PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map；源码定位 L87–L87。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-selected-closure-selectedtime-flatmap-closure-sig1"></a>
### <code>PowerChartView.selected.closure@selectedtime-flatmap</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap#closure#closure(time)#callsite#selectedTime.flatMap
完整签名：closure(time)；起止行：91–91；访问级别：private；所属类型/上下文：PowerChartView.selected。
功能与设计目的：当 selectedTime 存在时查最近 PowerPoint；否则返回 nil。
输入参数：索引参数：time；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.selected.closure@selectedtime-flatmap 调用点按源码执行；L91–L91：<code>selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map { points[$0] } }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected#getter#private var selected: PowerPoint? { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.selected；父 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected#getter#private var selected: PowerPoint? { get }。
语法位置：PowerChartView.selected.closure@selectedtime-flatmap；源码定位 L91–L91。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 time；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。

<a id="sym-powerchartview-powerchartview-selected-closure-selectedtime-flatmap-closure-selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at-closure-sig1"></a>
### <code>PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at</code>
Symbol_ID: src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at#closure#closure($0)#callsite#selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at:
完整签名：closure($0)；起止行：91–91；访问级别：private；所属类型/上下文：PowerChartView.selected。
功能与设计目的：比较候选样本与目标时间的距离，供最近点索引算法选择样本。
输入参数：索引参数：$0；捕获值见条目末尾。
返回值与错误：按闭包末表达式返回映射元素；具体类型由调用点推断。 闭包未声明 throws；错误传播由调用 API 类型决定。
实现流程：在 PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at 调用点按源码执行；L91–L91：<code>selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map { points[$0] } }</code>。
调用关系：直接调用者 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected#getter#private var selected: PowerPoint? { get }</code>；直接被调者 Symbol_ID：未知（CSV 未记录）；框架动态调用：Swift 标准库集合操作；同步逐项调用。
状态与副作用：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。
并发及生命周期：由调用点同步执行；未声明并发或 actor 隔离。
边界条件：闭包无独立分支；运行范围由父 Chart/集合/视图状态决定。
算法及性能：遍历显示轨迹/采样，时间 O(n)，图元与返回集合随输入规模增长；资源未实测。
需求及验证证据：需求编号：当前函数索引未标注需求编号；索引关联测试：当前函数索引未记录测试证据；验证状态：本轮未运行。
父实现体：PowerChartView.selected.closure@selectedtime-flatmap；父 Symbol_ID：<code>src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#PowerChartView.selected.closure@selectedtime-flatmap#closure#closure(time)#callsite#selectedTime.flatMap</code>。
语法位置：PowerChartView.selected.closure@selectedtime-flatmap.closure@selectedtime-flatmap-time-in-nearestsampleindex-points-to-time-at；源码定位 L91–L91。
触发条件：Swift 标准库集合操作；同步逐项调用；这是源码调用语义。
捕获值：未发现可确认的外层值引用；未见显式捕获列表。
输入、输出与状态变化：输入 $0；返回 按闭包末表达式返回映射元素；具体类型由调用点推断。；状态变化：只返回谓词/映射值，不直接改 PanelModel 或 PowerHistory。。
