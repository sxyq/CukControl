# CaptureReport.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/History/CaptureReport.swift`  
需求 R-10 曲线、R-11 采集报告。CaptureTraceView 构造报告模型；同步值计算，无 Actor。当前 Core XCTest 未发现 CaptureReport 直接用例；未执行。

## 类型与属性

| 类型 | 全部属性 | 含义 |
| --- | --- | --- |
| `CaptureReportMetric` | cases power/voltage/current/energy/charge；`index`、`unit` | 五类图表指标及 W/V/A/Wh/mAh |
| `CaptureReportPoint` | id、time、sample、energyWh、chargeMAh、segment、isBoundary | 采样点或窗口边界点 |
| `CaptureReportTotals` | energyWh、chargeMAh、retainedObservedSeconds、unretainedSampleSeconds、effectiveSeconds、peakPower、sampleCount、containsSharedChannel | 报告汇总字段 |
| `CaptureReportPiece` | record、range、isWholeRecord、retainedObservedSeconds | 内部裁切片段 |
| `CaptureReportPort` | port、pieces、points、maxima；id | 单端口报告模型 |

## 实现体

<a id="sym-capturereport-capturereportmetric-index-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.index#getter#public var index: Int { get }`
### CaptureReportMetric.index（getter）
**完整签名：** `public var index: Int { get }`
**所属类型：** `CaptureReportMetric`
**起止行：** 6–14
**访问级别：** public
**功能与设计目的：** 返回图表指标在投影数组中的 0-based 位置。
**输入参数：** 当前 metric case。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 0…4 索引；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 按 case 固定映射。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读，无 Actor。
**边界条件：** case 顺序对应 power/voltage/current/energy/charge。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportmetric-unit-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.unit#getter#public var unit: String { get }`
### CaptureReportMetric.unit（getter）
**完整签名：** `public var unit: String { get }`
**所属类型：** `CaptureReportMetric`
**起止行：** 16–18
**访问级别：** public
**功能与设计目的：** 返回指标显示单位。
**输入参数：** 当前 metric case。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** W/V/A/Wh/mAh；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** switch 返回常量。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 单位与 enum case 一一对应。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportmetric-value-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.value(_:)#method#public func value(_ point: CaptureReportPoint) -> Double`
### CaptureReportMetric.value(_:)（method）
**完整签名：** `public func value(_ point: CaptureReportPoint) -> Double`
**所属类型：** `CaptureReportMetric`
**起止行：** 20–29
**访问级别：** public
**功能与设计目的：** 读取报告点的指定指标值。
**输入参数：** CaptureReportPoint。；CSV 参数：_ point: CaptureReportPoint
**返回值与错误：** W/V/A/Wh/mAh 对应 Double；共享乘客返回 -1。；CSV 返回语义：Double
**实现流程：** 先排除 sharedPassenger，再按 case 取 sample 或累计值。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.maxima(for:)#method#public static func maxima(for points: [CaptureReportPoint]) -> [Double]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 共享乘客不绘制任何指标。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；未发现针对 CaptureReport 计算与构造的直接 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportmetric-maxima-for-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.maxima(for:)#method#public static func maxima(for points: [CaptureReportPoint]) -> [Double]`
### CaptureReportMetric.maxima(for:)（method）
**完整签名：** `public static func maxima(for points: [CaptureReportPoint]) -> [Double]`
**所属类型：** `CaptureReportMetric`
**起止行：** 31–39
**访问级别：** public
**功能与设计目的：** 求五类图表指标各自最大值。
**输入参数：** 报告点数组。；CSV 参数：for points: [CaptureReportPoint]
**返回值与错误：** 长度 allCases.count 的数组；空输入全 0。；CSV 返回语义：[Double]
**实现流程：** 创建零数组；遍历每个点及指标；更新对应最大值。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.value(_:)#method#public func value(_ point: CaptureReportPoint) -> Double
**状态与副作用：** 分配结果数组。
**并发及生命周期：** 同步纯计算。
**边界条件：** 空输入保持全零。
**算法及性能：** O(points×5)，空间 5。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportpoint-init-id-time-sample-energywh-chargemah-segment-isboundary-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPoint.init(id:time:sample:energyWh:chargeMAh:segment:isBoundary:)#initializer#public init(id: String, time: Date, sample: CaptureSample, energyWh: Double, chargeMAh: Double, segment: String, isBoundary: Bool)`
### CaptureReportPoint.init(id:time:sample:energyWh:chargeMAh:segment:isBoundary:)（initializer）
**完整签名：** `public init(id: String, time: Date, sample: CaptureSample, energyWh: Double, chargeMAh: Double, segment: String, isBoundary: Bool)`
**所属类型：** `CaptureReportPoint`
**起止行：** 51–60
**访问级别：** public
**功能与设计目的：** 构造报告曲线点及边界标记。
**输入参数：** id、绝对 time、sample、累计 Wh/mAh、segment、isBoundary。；CSV 参数：id: String, time: Date, sample: CaptureSample, energyWh: Double, chargeMAh: Double, segment: String, isBoundary: Bool
**返回值与错误：** 字段逐项保存；不抛错。；CSV 返回语义：Void (implicit)
**实现流程：** 逐字段赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 仅构造值。
**并发及生命周期：** 同步值类型；未声明 Sendable。
**边界条件：** 不验证单位或时间。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereporttotals-add-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportTotals.add(_:)#method#mutating func add(_ value: Self)`
### CaptureReportTotals.add(_:)（method）
**完整签名：** `mutating func add(_ value: Self)`
**所属类型：** `CaptureReportTotals`
**起止行：** 73–82
**访问级别：** internal（未显式声明）
**功能与设计目的：** 将片段汇总加入报告总量。
**输入参数：** 另一个 CaptureReportTotals。；CSV 参数：_ value: Self
**返回值与错误：** 无返回/错误。；CSV 返回语义：Void (implicit)
**实现流程：** 逐项累加能量、电量、时长、样本数；peak 取 max；shared 标记 OR。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改 self。
**并发及生命周期：** 同步可变值方法。
**边界条件：** 输入字段需同单位/范围。
**算法及性能：** 固定字段 O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；未发现针对 CaptureReport 计算与构造的直接 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportpiece-unretainedsamples-in-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.unretainedSamples(in:)#method#private func unretainedSamples(in requested: ClosedRange<Date>) -> Double`
### CaptureReportPiece.unretainedSamples(in:)（method）
**完整签名：** `private func unretainedSamples(in requested: ClosedRange<Date>) -> Double`
**所属类型：** `CaptureReportPiece`
**起止行：** 91–97
**访问级别：** private
**功能与设计目的：** 估算采样上限造成的未保留样本秒数。
**输入参数：** requested 日期区间。；CSV 参数：in requested: ClosedRange<Date>
**返回值与错误：** 非负秒数；不抛错。；CSV 返回语义：Double
**实现流程：** 完整样本返回 0；否则取最后保留点绝对时间，与 piece/requested 求交，再求时长。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.totals(in:)#method#func totals(in requested: ClosedRange<Date>) -> CaptureReportTotals?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.unretainedSamples(in:).closure@let-omittedfrom-record-stats-samples-last-map#closure#closure($0)#callsite#let omittedFrom = record.stats.samples.last.map
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 无样本时 omittedFrom 为 record.startedAt；结果下限 0。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportpiece-unretainedsamples-in-closure-let-omittedfrom-record-stats-samples-last-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.unretainedSamples(in:).closure@let-omittedfrom-record-stats-samples-last-map#closure#closure($0)#callsite#let omittedFrom = record.stats.samples.last.map`
### CaptureReportPiece.unretainedSamples(in:).closure@let-omittedfrom-record-stats-samples-last-map（closure）
**完整签名：** `closure($0)`
**所属类型：** `CaptureReportPiece.unretainedSamples(in:)`
**起止行：** 93–93
**访问级别：** private
**功能与设计目的：** 将最后保留样本的相对秒数换成绝对时刻。
**输入参数：** CaptureSample；捕获 startedAt。；CSV 参数：$0
**返回值与错误：** Date。；CSV 返回语义：Void (implicit)
**实现流程：** startedAt.addingTimeInterval(sample.t)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.unretainedSamples(in:)#method#private func unretainedSamples(in requested: ClosedRange<Date>) -> Double；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无状态变化。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** samples 空时闭包不执行。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.unretainedSamples(in:)#method#private func unretainedSamples(in requested: ClosedRange<Date>) -> Double`
**语法位置：** samples.last.map(absolute time)#1
**触发条件：** samples 有末项时。
**捕获值：** record.startedAt。
**闭包输入输出：** CaptureSample -> Date。
**闭包状态变化：** 无。

<a id="sym-capturereport-capturereportpiece-totals-in-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.totals(in:)#method#func totals(in requested: ClosedRange<Date>) -> CaptureReportTotals?`
### CaptureReportPiece.totals(in:)（method）
**完整签名：** `func totals(in requested: ClosedRange<Date>) -> CaptureReportTotals?`
**所属类型：** `CaptureReportPiece`
**起止行：** 99–124
**访问级别：** internal（未显式声明）
**功能与设计目的：** 计算片段在请求窗口中的能量、电量和样本汇总。
**输入参数：** requested 日期区间。；CSV 参数：in requested: ClosedRange<Date>
**返回值与错误：** 不相交 nil；相交返回 totals。；CSV 返回语义：CaptureReportTotals?
**实现流程：** 裁切区间；整条记录全覆盖则复用 accumulator 总计；否则转相对秒、调用 statistics 重算，并加入未保留秒。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPiece.unretainedSamples(in:)#method#private func unretainedSamples(in requested: ClosedRange<Date>) -> Double
**状态与副作用：** 读取 record，无变更。
**并发及生命周期：** 同步纯读。
**边界条件：** lower>upper 返回 nil；完整记录快捷路径要求整段覆盖。
**算法及性能：** 重算路径 O(samples)。
**需求及验证证据：** 需求编号：R-11；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportport-id-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.id#getter#public var id: Int { get }`
### CaptureReportPort.id（getter）
**完整签名：** `public var id: Int { get }`
**所属类型：** `CaptureReportPort`
**起止行：** 132–132
**访问级别：** public
**功能与设计目的：** 提供 Identifiable 键。
**输入参数：** port。；CSV 参数：索引未列参数；见完整签名。
**返回值与错误：** 端口整数。；CSV 返回语义：Void (implicit)
**实现流程：** 直接返回 port。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步纯读。
**边界条件：** 不验证端口范围。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportport-totals-in-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:)#method#public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals`
### CaptureReportPort.totals(in:)（method）
**完整签名：** `public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals`
**所属类型：** `CaptureReportPort`
**起止行：** 134–138
**访问级别：** public
**功能与设计目的：** 合并端口所有片段在指定窗口中的统计。
**输入参数：** range 日期闭区间。；CSV 参数：in range: ClosedRange<Date>
**返回值与错误：** CaptureReportTotals；不抛错。；CSV 返回语义：CaptureReportTotals
**实现流程：** reduce(into:) 遍历 pieces；非 nil 片段 totals 合并到 result。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:).closure@pieces-reduce-into-capturereporttotals#closure#closure(result, piece)#callsite#pieces.reduce(into: CaptureReportTotals())
**状态与副作用：** 创建并修改局部汇总值。
**并发及生命周期：** 同步计算。
**边界条件：** 无交集片段忽略。
**算法及性能：** O(pieces×采样重算)。
**需求及验证证据：** 需求编号：R-11；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportport-totals-in-closure-pieces-reduce-into-capturereporttotals-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:).closure@pieces-reduce-into-capturereporttotals#closure#closure(result, piece)#callsite#pieces.reduce(into: CaptureReportTotals())`
### CaptureReportPort.totals(in:).closure@pieces-reduce-into-capturereporttotals（closure）
**完整签名：** `closure(result, piece)`
**所属类型：** `CaptureReportPort.totals(in:)`
**起止行：** 135–137
**访问级别：** public
**功能与设计目的：** 逐片段合并请求窗口内汇总。
**输入参数：** inout result、piece；捕获 range。；CSV 参数：result, piece
**返回值与错误：** Void。；CSV 返回语义：Void (implicit)
**实现流程：** piece.totals(range) 非 nil 时调用 result.add。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:)#method#public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改局部 result。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** nil 片段跳过。
**算法及性能：** 每片 O(1) 或线性重算。
**需求及验证证据：** 需求编号：R-11；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:)#method#public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals`
**语法位置：** pieces.reduce(into: CaptureReportTotals())#1
**触发条件：** 每个 piece 参与汇总时。
**捕获值：** range。
**闭包输入输出：** (inout totals,piece)->Void。
**闭包状态变化：** 修改局部累加值。

<a id="sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self`
### CaptureReportPort.build(port:selectedRecord:records:window:)（method）
**完整签名：** `public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self`
**所属类型：** `CaptureReportPort`
**起止行：** 140–222
**访问级别：** public
**功能与设计目的：** 合并同设备同端口的历史记录为窗口报告曲线。
**输入参数：** port、selectedRecord、records、绝对日期 window。；CSV 参数：port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>
**返回值与错误：** 包含 pieces、points、maxima 的报告对象。；CSV 返回语义：Self
**实现流程：** 筛候选；扣除重叠区间；排序片段；遍历 samples 裁切并积分 Wh/mAh；构造内部/边界点并去重时间；累计基线、gap segment 与观测秒；排序点并求 maxima。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:)#initializer#init(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil)；src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#CapturePortReportView.init(selectedRecord:records:exportDirectory:).closure@ports-1-4-map#closure#closure($0)#callsite#ports = (1...4).map；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.reportCandidates(_:port:selected:within:)#method#public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>) -> [CaptureResult]；src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportMetric.maxima(for:)#method#public static func maxima(for points: [CaptureReportPoint]) -> [Double]；src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:).closure@pieces-sort#closure#closure($0, $1)#callsite#pieces.sort；src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:).closure@points-sort#closure#closure($0, $1)#callsite#points.sort；src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.totals(in:)#method#public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals；src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:)#method#private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>]
**状态与副作用：** 分配片段/点数组与集合；不改 records。
**并发及生命周期：** 同步计算，由调用方执行；无 Actor。
**边界条件：** 处理窗口裁切、缺测、重叠、重复时间与共享乘客。
**算法及性能：** 随样本数及区间片段数增长，排序 O(p log p + q log q)，空间 O(点数)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportport-build-port-selectedrecord-records-window-closure-pieces-sort-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:).closure@pieces-sort#closure#closure($0, $1)#callsite#pieces.sort`
### CaptureReportPort.build(port:selectedRecord:records:window:).closure@pieces-sort（closure）
**完整签名：** `closure($0, $1)`
**所属类型：** `CaptureReportPort.build(port:selectedRecord:records:window:)`
**起止行：** 153–153
**访问级别：** public
**功能与设计目的：** 按片段开始时间排序。
**输入参数：** 两个 piece。；CSV 参数：$0, $1
**返回值与错误：** 左侧 lowerBound 较早时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 比较 range.lowerBound。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 原地重排局部 pieces。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 同起点无次级顺序。
**算法及性能：** 比较 O(1)，排序 O(p log p)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self`
**语法位置：** pieces.sort(start-date)#1
**触发条件：** 片段生成后。
**捕获值：** 无。
**闭包输入输出：** (Piece,Piece)->Bool。
**闭包状态变化：** 重排 pieces。

<a id="sym-capturereport-capturereportport-build-port-selectedrecord-records-window-closure-points-sort-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:).closure@points-sort#closure#closure($0, $1)#callsite#points.sort`
### CaptureReportPort.build(port:selectedRecord:records:window:).closure@points-sort（closure）
**完整签名：** `closure($0, $1)`
**所属类型：** `CaptureReportPort.build(port:selectedRecord:records:window:)`
**起止行：** 220–220
**访问级别：** public
**功能与设计目的：** 按绝对时间排序图表点。
**输入参数：** 两个 point。；CSV 参数：$0, $1
**返回值与错误：** 左侧 time 更早时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 比较 time。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 原地重排局部 points。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 相同时间未设次级排序。
**算法及性能：** O(q log q)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self`
**语法位置：** points.sort(time)#1
**触发条件：** 所有报告点构造完成后。
**捕获值：** 无。
**闭包输入输出：** (Point,Point)->Bool。
**闭包状态变化：** 重排 points。

<a id="sym-capturereport-capturereportport-uncovered-by-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:)#method#private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>]`
### CaptureReportPort.uncovered(_:by:)（method）
**完整签名：** `private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>]`
**所属类型：** `CaptureReportPort`
**起止行：** 224–234
**访问级别：** private
**功能与设计目的：** 从目标日期区间扣除已占用片段。
**输入参数：** range 与 claimed 区间数组。；CSV 参数：_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]
**返回值与错误：** 未覆盖 ClosedRange<Date> 数组。；CSV 返回语义：[ClosedRange<Date>]
**实现流程：** 以 [range] 起始；依次减 occupied；不相交则保留，重叠则拆左右剩余区间。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range#closure#closure(remaining, occupied)#callsite#claimed.reduce([range])
**状态与副作用：** 创建区间数组。
**并发及生命周期：** 同步纯计算。
**边界条件：** <=/>= 端点按不相交处理，闭区间端点可相接。
**算法及性能：** 随 claimed 和片段数增长；最多产生左右两段。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capturereport-capturereportport-uncovered-by-closure-claimed-reduce-range-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range#closure#closure(remaining, occupied)#callsite#claimed.reduce([range])`
### CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range（closure）
**完整签名：** `closure(remaining, occupied)`
**所属类型：** `CaptureReportPort.uncovered(_:by:)`
**起止行：** 225–233
**访问级别：** private
**功能与设计目的：** 逐个 claimed 区间更新剩余范围。
**输入参数：** remaining 与 occupied；捕获初始 range。；CSV 参数：remaining, occupied
**返回值与错误：** 下一轮范围数组。；CSV 返回语义：Void (implicit)
**实现流程：** 对 remaining 调 flatMap 并拆分 occupied 覆盖段。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:)#method#private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>]；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range.closure@remaining-flatmap#closure#closure(part)#callsite#remaining.flatMap
**状态与副作用：** 生成新范围数组。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 端点相等依源码条件归入不相交。
**算法及性能：** 随剩余片段数增长。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:)#method#private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>]`
**语法位置：** claimed.reduce([range])#1
**触发条件：** 每个占用区间依次处理。
**捕获值：** 初始 range。
**闭包输入输出：** (ranges,occupied)->ranges。
**闭包状态变化：** 产生新范围数组。

<a id="sym-capturereport-capturereportport-uncovered-by-closure-claimed-reduce-range-closure-remaining-flatmap-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range.closure@remaining-flatmap#closure#closure(part)#callsite#remaining.flatMap`
### CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range.closure@remaining-flatmap（closure）
**完整签名：** `closure(part)`
**所属类型：** `CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range`
**起止行：** 226–232
**访问级别：** private
**功能与设计目的：** 处理单个剩余片段与占用区间的关系。
**输入参数：** part；捕获 occupied。；CSV 参数：part
**返回值与错误：** 不相交返回单项；相交返回左右零到两项。；CSV 返回语义：Void (implicit)
**实现流程：** 判不相交；否则按 lower/upper 边界追加左/右区间。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range#closure#closure(remaining, occupied)#callsite#claimed.reduce([range])；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 建局部 result。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 只在占用边界严格位于 part 内时追加。
**算法及性能：** O(1)，最多输出两段。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range#closure#closure(remaining, occupied)#callsite#claimed.reduce([range])`
**语法位置：** remaining.flatMap(split part)#1
**触发条件：** 每轮对每个剩余片段处理。
**捕获值：** occupied。
**闭包输入输出：** range->[range]。
**闭包状态变化：** 创建结果数组。



