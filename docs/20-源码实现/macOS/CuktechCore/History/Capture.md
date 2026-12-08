# Capture.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/History/Capture.swift`

## 类型与属性

| 类型 | 属性与常量 |
| --- | --- |
| `CaptureSample` | `id`, `t`, `voltage`, `current`, `power`, `live`, `state`, `sharedPassenger`, `maximumInterval`；CodingKeys 为 `t/voltage/current/power/live/state/sharedPassenger` |
| `CaptureStatistics` | `outputEnergyWh`, `outputChargeMAh`, `observedSeconds`, `effectiveSeconds`, `totalSeconds`, `sampleCount`, `peakPower`, `containsSharedChannel`, `missingSeconds`, `idleSeconds`, `averagePower` |
| `CaptureOutputPoint` | `id`, `t`, `outputEnergyWh`, `outputChargeMAh`, `hasMeasuredInterval` |
| `CaptureAccumulator` | `sampleCount`, `energyWh`, `outputEnergyWh`, `outputChargeMAh`, `peakPower`, `effectiveSeconds`, `voltageChanges`, `minVoltage`, `maxVoltage`, `peakCurrent`, `voltSeconds`, `ampSeconds`, `lastVoltage`, `lastCurrent`, `lastPower`, `lastSampleAt`, `firstActiveAt`, `lastActiveAt`, `sharedChannelSeen`, `containsSharedChannel`, `samples`, `sampleCap=7200`, `maximumSampleGap=1.5`, `hasCompleteSamples`, `prev`, `firstSampleAt`；CodingKeys 列出可持久化累计字段 |
| `CaptureEndReason` | `noLoad`, `noData`, `disconnected`, `stopped`, `text`, `shortText` |
| `CaptureResult` | `id`, `archiveGroupID`, `portIndex`, `portName`, `startedAt`, `endedAt`, `stats`, `reason`, `firmware`, `deviceAddress`, `deviceName`, `deviceLabel`, `totalSeconds`, `activeSeconds`、电压/电流/功率文本、能量/电量文本、时长文本、`defaultFileName`、`summaryText` |

时间 `t` 为采集相对秒；电压 V、电流 A、功率 W；积分单位 Wh、mAh、V·s、A·s。空载仍保留样本；共用通道乘客保留原读数但不参与单口积分。

## 实现体

<a id="sym-capture-capturesample-id-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureSample.id#getter#public var id: Double { get }`
### CaptureSample.id（getter）
**所属类型：** `CaptureSample`
**完整签名：** `public var id: Double { get }`
**起止行：** 16–16
**访问级别：** public
**功能与设计目的：** 相对秒 t 作为 Identifiable 标识。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 返回 t。
**实现流程：** 返回 t。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位秒；O(1)。
**算法及性能：** 单位秒；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturesample-init-t-voltage-current-power-live-state-sharedpassenger-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureSample.init(t:voltage:current:power:live:state:sharedPassenger:)#initializer#public init(t: Double, voltage: Double, current: Double, power: Double, live: Bool, state: UInt8? = nil, sharedPassenger: Bool? = nil)`
### CaptureSample.init(t:voltage:current:power:live:state:sharedPassenger:)（initializer）
**所属类型：** `CaptureSample`
**完整签名：** `public init(t: Double, voltage: Double, current: Double, power: Double, live: Bool, state: UInt8? = nil, sharedPassenger: Bool? = nil)`
**起止行：** 34–43
**访问级别：** public
**功能与设计目的：** 保存采样时间、V/A/W、带载与可选状态。
**输入参数：** t: Double, voltage: Double, current: Double, power: Double, live: Bool, state: UInt8? = nil, sharedPassenger: Bool? = nil
**返回值与错误：** 逐字段赋值；maximumInterval 用默认无穷值。
**实现流程：** 逐字段赋值；maximumInterval 用默认无穷值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** t 为相对秒；不验证输入。
**算法及性能：** t 为相对秒；不验证输入。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturesample-issharedchannel-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureSample.isSharedChannel#getter#public var isSharedChannel: Bool { get }`
### CaptureSample.isSharedChannel（getter）
**所属类型：** `CaptureSample`
**完整签名：** `public var isSharedChannel: Bool { get }`
**起止行：** 45–45
**访问级别：** public
**功能与设计目的：** 识别共用通道样本。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** state==0x11 或 sharedPassenger==true。
**实现流程：** state==0x11 或 sharedPassenger==true。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 任一成立为 true；O(1)。
**算法及性能：** 任一成立为 true；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturesample-integral-to-in-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureSample.integral(to:in:maximumGap:)#method#public func integral(to next: CaptureSample, in range: ClosedRange<Double>? = nil, maximumGap: Double) -> (seconds: Double, wh: Double, vs: Double, amps: Double)?`
### CaptureSample.integral(to:in:maximumGap:)（method）
**所属类型：** `CaptureSample`
**完整签名：** `public func integral(to next: CaptureSample, in range: ClosedRange<Double>? = nil, maximumGap: Double) -> (seconds: Double, wh: Double, vs: Double, amps: Double)?`
**起止行：** 48–64
**访问级别：** public
**功能与设计目的：** 计算相邻样本在选定区间的实测积分。
**输入参数：** to next: CaptureSample, in range: ClosedRange<Double>? = nil, maximumGap: Double) -> (seconds: Double, wh: Double, vs: Double, amps: Double
**返回值与错误：** 拒绝乘客、无效/超长间隔、负功率与共享状态切换；截取范围；空载终点只计秒；同档电压线性插值，跨档保持前值。
**实现流程：** 拒绝乘客、无效/超长间隔、负功率与共享状态切换；截取范围；空载终点只计秒；同档电压线性插值，跨档保持前值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 不改样本。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** dt 秒；Wh 除 3600；同档阈值 0.35V；无效区间 nil。
**算法及性能：** dt 秒；Wh 除 3600；同档阈值 0.35V；无效区间 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturestatistics-missingseconds-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.missingSeconds#getter#public var missingSeconds: Double { get }`
### CaptureStatistics.missingSeconds（getter）
**所属类型：** `CaptureStatistics`
**完整签名：** `public var missingSeconds: Double { get }`
**起止行：** 77–77
**访问级别：** public
**功能与设计目的：** 计算总范围中未观测秒数。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** max(0,totalSeconds-observedSeconds)。
**实现流程：** max(0,totalSeconds-observedSeconds)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 不返回负值；O(1)。
**算法及性能：** 不返回负值；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturestatistics-idleseconds-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.idleSeconds#getter#public var idleSeconds: Double { get }`
### CaptureStatistics.idleSeconds（getter）
**所属类型：** `CaptureStatistics`
**完整签名：** `public var idleSeconds: Double { get }`
**起止行：** 78–78
**访问级别：** public
**功能与设计目的：** 计算已观测但无效输出的秒数。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** max(0,observedSeconds-effectiveSeconds)。
**实现流程：** max(0,observedSeconds-effectiveSeconds)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 不返回负值；O(1)。
**算法及性能：** 不返回负值；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturestatistics-averagepower-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.averagePower#getter#public var averagePower: Double { get }`
### CaptureStatistics.averagePower（getter）
**所属类型：** `CaptureStatistics`
**完整签名：** `public var averagePower: Double { get }`
**起止行：** 80–80
**访问级别：** public
**功能与设计目的：** 按带载时间折算平均瓦数。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 有效时长正数时 Wh*3600/seconds，否则 0。
**实现流程：** 有效时长正数时 Wh*3600/seconds，否则 0。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 W；O(1)。
**算法及性能：** 单位 W；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturestatistics-init-samples-in-maximumgap-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.init(samples:in:maximumGap:)#initializer#public init(samples: [CaptureSample], in range: ClosedRange<Double>? = nil, maximumGap: Double = CaptureAccumulator.maximumSampleGap)`
### CaptureStatistics.init(samples:in:maximumGap:)（initializer）
**所属类型：** `CaptureStatistics`
**完整签名：** `public init(samples: [CaptureSample], in range: ClosedRange<Double>? = nil, maximumGap: Double = CaptureAccumulator.maximumSampleGap)`
**起止行：** 82–138
**访问级别：** public
**功能与设计目的：** 按时间范围累计样本数、峰值、实测区间、Wh 和 mAh。
**输入参数：** samples: [CaptureSample], in range: ClosedRange<Double>? = nil, maximumGap: Double = CaptureAccumulator.maximumSampleGap
**返回值与错误：** 扫描最早/最晚并判断顺序；选择显式或全范围；有序用二分定位区间和边界样本，无序全扫；对有效相邻段调用 accumulate。
**实现流程：** 扫描最早/最晚并判断顺序；选择显式或全范围；有序用二分定位区间和边界样本，无序全扫；对有效相邻段调用 accumulate。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.accumulate(_:index:in:maximumGap:)#method#private mutating func accumulate(_ samples: [CaptureSample], index: Int, in range: ClosedRange<Double>, maximumGap: Double)
**状态与副作用：** 初始化统计字段。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 缺测/负值/共享段不插补；空样本范围为 0...0；O(n) 无序或 O(log n+k) 有序。
**算法及性能：** 缺测/负值/共享段不插补；空样本范围为 0...0；O(n) 无序或 O(log n+k) 有序。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-capturestatistics-accumulate-index-in-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.accumulate(_:index:in:maximumGap:)#method#private mutating func accumulate(_ samples: [CaptureSample], index: Int, in range: ClosedRange<Double>, maximumGap: Double)`
### CaptureStatistics.accumulate(_:index:in:maximumGap:)（method）
**所属类型：** `CaptureStatistics`
**完整签名：** `private mutating func accumulate(_ samples: [CaptureSample], index: Int, in range: ClosedRange<Double>, maximumGap: Double)`
**起止行：** 140–149
**访问级别：** private
**功能与设计目的：** 把一段有效相邻样本积分加入统计。
**输入参数：** _ samples: [CaptureSample], index: Int, in range: ClosedRange<Double>, maximumGap: Double
**返回值与错误：** 调用 integral；累加 observed 秒、Wh、A·s/3.6；当前 live 时累加 effectiveSeconds；更新共享标记。
**实现流程：** 调用 integral；累加 observed 秒、Wh、A·s/3.6；当前 live 时累加 effectiveSeconds；更新共享标记。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureStatistics.init(samples:in:maximumGap:)#initializer#public init(samples: [CaptureSample], in range: ClosedRange<Double>? = nil, maximumGap: Double = CaptureAccumulator.maximumSampleGap)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** mutating 统计字段。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 积分无效直接返回；index 必须指向非首样本。
**算法及性能：** 积分无效直接返回；index 必须指向非首样本。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureoutputpoint-id-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureOutputPoint.id#getter#public var id: Double { get }`
### CaptureOutputPoint.id（getter）
**所属类型：** `CaptureOutputPoint`
**完整签名：** `public var id: Double { get }`
**起止行：** 153–153
**访问级别：** public
**功能与设计目的：** 以 t 作为曲线点 ID。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 返回 t。
**实现流程：** 返回 t。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** t 单位秒。
**算法及性能：** t 单位秒。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureoutputpoint-accumulating-samples-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureOutputPoint.accumulating(samples:maximumGap:)#method#static func accumulating(samples: [CaptureSample], maximumGap: Double) -> [CaptureOutputPoint]`
### CaptureOutputPoint.accumulating(samples:maximumGap:)（method）
**所属类型：** `CaptureOutputPoint`
**完整签名：** `static func accumulating(samples: [CaptureSample], maximumGap: Double) -> [CaptureOutputPoint]`
**起止行：** 160–163
**访问级别：** internal（未显式声明）
**功能与设计目的：** 从样本生成累计输出点。
**输入参数：** samples: [CaptureSample], maximumGap: Double
**返回值与错误：** 创建 isOrdered 并调用重载。
**实现流程：** 创建 isOrdered 并调用重载。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureOutputPoint.accumulating(samples:maximumGap:isOrdered:)#method#static func accumulating(samples: [CaptureSample], maximumGap: Double, isOrdered: inout Bool) -> [CaptureOutputPoint]
**状态与副作用：** 无外部状态修改。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 具体扫描规则见重载。
**算法及性能：** 具体扫描规则见重载。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureoutputpoint-accumulating-samples-maximumgap-isordered-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureOutputPoint.accumulating(samples:maximumGap:isOrdered:)#method#static func accumulating(samples: [CaptureSample], maximumGap: Double, isOrdered: inout Bool) -> [CaptureOutputPoint]`
### CaptureOutputPoint.accumulating(samples:maximumGap:isOrdered:)（method）
**所属类型：** `CaptureOutputPoint`
**完整签名：** `static func accumulating(samples: [CaptureSample], maximumGap: Double, isOrdered: inout Bool) -> [CaptureOutputPoint]`
**起止行：** 165–180
**访问级别：** internal（未显式声明）
**功能与设计目的：** 遍历样本并累计 Wh/mAh。
**输入参数：** samples: [CaptureSample], maximumGap: Double, isOrdered: inout Bool
**返回值与错误：** 检查时间顺序；相邻样本调 integral；累加能量/电量并追加点，记录是否有实测段。
**实现流程：** 检查时间顺序；相邻样本调 integral；累加能量/电量并追加点，记录是否有实测段。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureOutputPoint.accumulating(samples:maximumGap:)#method#static func accumulating(samples: [CaptureSample], maximumGap: Double) -> [CaptureOutputPoint]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 写入 inout isOrdered。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 倒序不排序；O(n)。
**算法及性能：** 倒序不排序；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-outputenergywh-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.outputEnergyWh#getter#public var outputEnergyWh: Double { get }`
### CaptureAccumulator.outputEnergyWh（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var outputEnergyWh: Double { get }`
**起止行：** 188–188
**访问级别：** public
**功能与设计目的：** 提供累计能量别名。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 返回 energyWh。
**实现流程：** 返回 energyWh。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 Wh；O(1)。
**算法及性能：** 单位 Wh；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-outputchargemah-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.outputChargeMAh#getter#public var outputChargeMAh: Double { get }`
### CaptureAccumulator.outputChargeMAh（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var outputChargeMAh: Double { get }`
**起止行：** 190–190
**访问级别：** public
**功能与设计目的：** 把累计安秒换算为输出 mAh。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** ampSeconds/3.6。
**实现流程：** ampSeconds/3.6。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 mAh；O(1)。
**算法及性能：** 单位 mAh；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-containssharedchannel-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.containsSharedChannel#getter#public var containsSharedChannel: Bool { get }`
### CaptureAccumulator.containsSharedChannel（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var containsSharedChannel: Bool { get }`
**起止行：** 213–213
**访问级别：** public
**功能与设计目的：** 返回是否曾见共享通道。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** sharedChannelSeen==true。
**实现流程：** sharedChannelSeen==true。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** nil/false 为 false。
**算法及性能：** nil/false 为 false。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-hascompletesamples-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.hasCompleteSamples#getter#public var hasCompleteSamples: Bool { get }`
### CaptureAccumulator.hasCompleteSamples（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var hasCompleteSamples: Bool { get }`
**起止行：** 222–222
**访问级别：** public
**功能与设计目的：** 比较已存点与总采样数。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** samples.count==sampleCount。
**实现流程：** samples.count==sampleCount。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 达到 7200 点上限后可能 false。
**算法及性能：** 达到 7200 点上限后可能 false。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-init-startedat-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.init(startedAt:)#initializer#public init(startedAt: Date? = nil)`
### CaptureAccumulator.init(startedAt:)（initializer）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public init(startedAt: Date? = nil)`
**起止行：** 236–236
**访问级别：** public
**功能与设计目的：** 初始化累加器，可指定相对起点对应日期。
**输入参数：** startedAt: Date? = nil
**返回值与错误：** startedAt 赋给 firstSampleAt。
**实现流程：** startedAt 赋给 firstSampleAt。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 初始化值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** nil 时由首个 add 设定原点。
**算法及性能：** nil 时由首个 add 设定原点。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-statistics-in-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.statistics(in:)#method#public func statistics(in range: ClosedRange<Double>? = nil) -> CaptureStatistics`
### CaptureAccumulator.statistics(in:)（method）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public func statistics(in range: ClosedRange<Double>? = nil) -> CaptureStatistics`
**起止行：** 239–241
**访问级别：** public
**功能与设计目的：** 从保留样本重新生成 CaptureStatistics。
**输入参数：** in range: ClosedRange<Double>? = nil
**返回值与错误：** 调用 CaptureStatistics(samples:in:)。
**实现流程：** 调用 CaptureStatistics(samples:in:)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建结果值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 只统计当前保留 samples。
**算法及性能：** 只统计当前保留 samples。
**需求及验证证据：** 需求编号：R-11；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testSharedChannelOwnerAndPassengerSamplesAreIdentified::func testSharedChannelOwnerAndPassengerSamplesAreIdentified()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-cumulativeoutput-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.cumulativeOutput()#method#public func cumulativeOutput() -> [CaptureOutputPoint]`
### CaptureAccumulator.cumulativeOutput()（method）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public func cumulativeOutput() -> [CaptureOutputPoint]`
**起止行：** 244–246
**访问级别：** public
**功能与设计目的：** 生成原始采样累计 Wh/mAh 曲线。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 调用 accumulating，maximumGap=1.5。
**实现流程：** 调用 accumulating，maximumGap=1.5。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配点数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 不重采样/舍入；O(n)。
**算法及性能：** 不重采样/舍入；O(n)。
**需求及验证证据：** 需求编号：R-11；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-averagepower-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.averagePower#getter#public var averagePower: Double { get }`
### CaptureAccumulator.averagePower（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var averagePower: Double { get }`
**起止行：** 250–253
**访问级别：** public
**功能与设计目的：** 按有效带载秒数算平均功率。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 无正时长或能量返回 0；否则 Wh/(seconds/3600)。
**实现流程：** 无正时长或能量返回 0；否则 Wh/(seconds/3600)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 W；O(1)。
**算法及性能：** 单位 W；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-averagevoltage-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.averageVoltage#getter#public var averageVoltage: Double { get }`
### CaptureAccumulator.averageVoltage（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var averageVoltage: Double { get }`
**起止行：** 257–260
**访问级别：** public
**功能与设计目的：** 按有效秒数算平均电压。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 无正时长或 V·s 返回 0；否则 voltSeconds/effectiveSeconds。
**实现流程：** 无正时长或 V·s 返回 0；否则 voltSeconds/effectiveSeconds。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 V；O(1)。
**算法及性能：** 单位 V；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-averagecurrent-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.averageCurrent#getter#public var averageCurrent: Double { get }`
### CaptureAccumulator.averageCurrent（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var averageCurrent: Double { get }`
**起止行：** 262–265
**访问级别：** public
**功能与设计目的：** 按有效秒数算平均电流。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 无正时长或 A·s 返回 0；否则 ampSeconds/effectiveSeconds。
**实现流程：** 无正时长或 A·s 返回 0；否则 ampSeconds/effectiveSeconds。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 A；O(1)。
**算法及性能：** 单位 A；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-isactive-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.isActive#getter#public var isActive: Bool { get }`
### CaptureAccumulator.isActive（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var isActive: Bool { get }`
**起止行：** 268–270
**访问级别：** public
**功能与设计目的：** 判断最近一次读数仍在输出。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** lastVoltage*lastCurrent>0.05 且 lastVoltage>0.05。
**实现流程：** lastVoltage*lastCurrent>0.05 且 lastVoltage>0.05。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 固定阈值；O(1)。
**算法及性能：** 固定阈值；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-hasanydata-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.hasAnyData#getter#public var hasAnyData: Bool { get }`
### CaptureAccumulator.hasAnyData（getter）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public var hasAnyData: Bool { get }`
**起止行：** 272–272
**访问级别：** public
**功能与设计目的：** 判断是否至少采过一笔。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** sampleCount>0。
**实现流程：** sampleCount>0。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** O(1)。
**算法及性能：** O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureaccumulator-add-at-elapsed-sharedpassenger-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureAccumulator.add(_:at:elapsed:sharedPassenger:)#method#public mutating func add(_ d: PortData, at t: Date, elapsed: Double? = nil, sharedPassenger: Bool = false)`
### CaptureAccumulator.add(_:at:elapsed:sharedPassenger:)（method）
**所属类型：** `CaptureAccumulator`
**完整签名：** `public mutating func add(_ d: PortData, at t: Date, elapsed: Double? = nil, sharedPassenger: Bool = false)`
**起止行：** 274–315
**访问级别：** public
**功能与设计目的：** 更新单口累计状态并积分上一采样段。
**输入参数：** _ d: PortData, at t: Date, elapsed: Double? = nil, sharedPassenger: Bool = false
**返回值与错误：** 算 power/active；更新计数、最新值和共享标记；建立样本时间；样本数未到 7200 时保存原始点；带载更新峰值/电压范围/活动时间；前点积分有效时加 Wh/V·s/A·s/有效秒并判换档；保存 prev。
**实现流程：** 算 power/active；更新计数、最新值和共享标记；建立样本时间；样本数未到 7200 时保存原始点；带载更新峰值/电压范围/活动时间；前点积分有效时加 Wh/V·s/A·s/有效秒并判换档；保存 prev。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** mutating 统计、samples、prev。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 空载也计数；达到 cap 后只停存样本，统计继续；gap 超 1.5 秒不积分。
**算法及性能：** 空载也计数；达到 cap 后只停存样本，统计继续；gap 超 1.5 秒不积分。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testCsvExport::func testCsvExport()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testGapIsSkipped::func testGapIsSkipped()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testIdleDoesNotCount::func testIdleDoesNotCount()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testResultFormatting::func testResultFormatting()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testSampleCap::func testSampleCap()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testSharedChannelOwnerAndPassengerSamplesAreIdentified::func testSharedChannelOwnerAndPassengerSamplesAreIdentified()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testSmallJitterIsSameRail::func testSmallJitterIsSameRail()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testSteadyLoad::func testSteadyLoad()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testUnplugIsNotARailChange::func testUnplugIsNotARailChange()`；`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testVoltageStepIsNotAveraged::func testVoltageStepIsNotAveraged()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureendreason-text-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureEndReason.text#getter#public var text: String { get }`
### CaptureEndReason.text（getter）
**所属类型：** `CaptureEndReason`
**完整签名：** `public var text: String { get }`
**起止行：** 329–336
**访问级别：** public
**功能与设计目的：** 给结束原因生成完整提示。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 按四种 case 返回对应固定文案。
**实现流程：** 按四种 case 返回对应固定文案。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 文案内 30 秒为源码固定。
**算法及性能：** 文案内 30 秒为源码固定。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureendreason-shorttext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureEndReason.shortText#getter#public var shortText: String { get }`
### CaptureEndReason.shortText（getter）
**所属类型：** `CaptureEndReason`
**完整签名：** `public var shortText: String { get }`
**起止行：** 338–345
**访问级别：** public
**功能与设计目的：** 给结束原因生成短标签。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 按 case 返回短文案。
**实现流程：** 按 case 返回短文案。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 固定枚举映射。
**算法及性能：** 固定枚举映射。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-id-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.id#getter#public var id: String { get }`
### CaptureResult.id（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var id: String { get }`
**起止行：** 350–353
**访问级别：** public
**功能与设计目的：** 生成记录 ID。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 拼开始 epoch 秒与端口；有设备地址时先保留 hex 字符并加前缀。
**实现流程：** 拼开始 epoch 秒与端口；有设备地址时先保留 hex 字符并加前缀。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.id.closure@return-deviceaddress-map#closure#closure($0)#callsite#return deviceAddress.map
**状态与副作用：** 字符串构造。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 无地址用时间/端口；无额外唯一性随机值。
**算法及性能：** 无地址用时间/端口；无额外唯一性随机值。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-id-closure-return-deviceaddress-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.id.closure@return-deviceaddress-map#closure#closure($0)#callsite#return deviceAddress.map`
### CaptureResult.id.closure@return-deviceaddress-map（closure）
**所属类型：** `CaptureResult.id`
**完整签名：** `closure($0)`
**起止行：** 352–352
**访问级别：** public
**功能与设计目的：** 筛出地址中的十六进制字符。
**输入参数：** $0
**返回值与错误：** 逐 Character 检查 isHexDigit。
**实现流程：** 逐 Character 检查 isHexDigit。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.id#getter#public var id: String { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 生成新字符串。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** O(n)。
**算法及性能：** O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.id#getter#public var id: String { get }`
**语法位置：** `return-deviceaddress-map`
**触发条件：** 父实现体执行相应 map、filter、sort、contains 或 first(where:) 时。
**捕获值：** 父实现体传入的当前样本/记录/局部集合。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 无外部状态变更。

<a id="sym-capture-captureresult-archivegroupid-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.archiveGroupID#getter#public var archiveGroupID: String { get }`
### CaptureResult.archiveGroupID（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var archiveGroupID: String { get }`
**起止行：** 354–357
**访问级别：** public
**功能与设计目的：** 生成同一归档记录组 ID。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 拼开始/结束 epoch 秒；有地址时前置原地址。
**实现流程：** 拼开始/结束 epoch 秒；有地址时前置原地址。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.archiveGroupID.closure@return-deviceaddress-map#closure#closure($0)#callsite#return deviceAddress.map
**状态与副作用：** 字符串构造。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 无地址仅用时间区间；不规范化地址。
**算法及性能：** 无地址仅用时间区间；不规范化地址。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-archivegroupid-closure-return-deviceaddress-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.archiveGroupID.closure@return-deviceaddress-map#closure#closure($0)#callsite#return deviceAddress.map`
### CaptureResult.archiveGroupID.closure@return-deviceaddress-map（closure）
**所属类型：** `CaptureResult.archiveGroupID`
**完整签名：** `closure($0)`
**起止行：** 356–356
**访问级别：** public
**功能与设计目的：** 拼接地址和时间段分组字符串。
**输入参数：** $0
**返回值与错误：** 把捕获 deviceAddress 加到 period 前。
**实现流程：** 把捕获 deviceAddress 加到 period 前。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.archiveGroupID#getter#public var archiveGroupID: String { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 生成 String。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 不筛选地址。
**算法及性能：** 不筛选地址。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.archiveGroupID#getter#public var archiveGroupID: String { get }`
**语法位置：** `return-deviceaddress-map`
**触发条件：** 父实现体执行相应 map、filter、sort、contains 或 first(where:) 时。
**捕获值：** 父实现体传入的当前样本/记录/局部集合。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 无外部状态变更。

<a id="sym-capture-captureresult-orderedarchivegroups-by-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:)#method#public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]`
### CaptureResult.orderedArchiveGroups(_:by:)（method）
**所属类型：** `CaptureResult`
**完整签名：** `public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]`
**起止行：** 359–374
**访问级别：** public
**功能与设计目的：** 按端口、优先 ID 和时间排列归档组。
**输入参数：** _ records: [CaptureResult], by preferredIDs: [String]
**返回值与错误：** 按 archiveGroupID 分组；记录 preferredIDs 首次序号；组内按 portIndex 排序；组间按 rank、开始倒序、结束倒序排序；返回 records。
**实现流程：** 按 archiveGroupID 分组；记录 preferredIDs 首次序号；组内按 portIndex 排序；组间按 rank、开始倒序、结束倒序排序；返回 records。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#DashboardView.archiveEntries#getter#private var archiveEntries: [CaptureArchiveEntry] { get }；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@ordered-sort#closure#closure($0, $1)#callsite#ordered.sort；src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map#closure#closure($0)#callsite#var ordered = groups.map；src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map-id-0-key-records-0-value-sorted#closure#closure($0, $1)#callsite#var ordered = groups.map { (id: $0.key, records: $0.value.sorted
**状态与副作用：** 创建临时字典、数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 未列入优先序组的 rank=-1，排在已编号组前；O(n+k log k)。
**算法及性能：** 未列入优先序组的 rank=-1，排在已编号组前；O(n+k log k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-orderedarchivegroups-by-closure-var-ordered-groups-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map#closure#closure($0)#callsite#var ordered = groups.map`
### CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map（closure）
**所属类型：** `CaptureResult.orderedArchiveGroups(_:by:)`
**完整签名：** `closure($0)`
**起止行：** 363–363
**访问级别：** public
**功能与设计目的：** 把分组映射为 ID 与端口有序记录。
**输入参数：** $0
**返回值与错误：** 取字典 key/value 并组内排序。
**实现流程：** 取字典 key/value 并组内排序。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:)#method#public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 临时 tuple 数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 每组排序。
**算法及性能：** 每组排序。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:)#method#public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]`
**语法位置：** `var-ordered-groups-map`
**触发条件：** 父实现体执行相应 map、filter、sort、contains 或 first(where:) 时。
**捕获值：** 父实现体传入的当前样本/记录/局部集合。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 无外部状态变更。

<a id="sym-capture-captureresult-orderedarchivegroups-by-closure-var-ordered-groups-map-closure-var-ordered-groups-map-id-0-key-records-0-value-sorted-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map.closure@var-ordered-groups-map-id-0-key-records-0-value-sorted#closure#closure($0, $1)#callsite#var ordered = groups.map { (id: $0.key, records: $0.value.sorted`
### CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map.closure@var-ordered-groups-map-id-0-key-records-0-value-sorted（closure）
**所属类型：** `CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map`
**完整签名：** `closure($0, $1)`
**起止行：** 363–363
**访问级别：** public
**功能与设计目的：** 比较组内两条 CaptureResult.portIndex，按端口序号升序排列当前归档组。
**输入参数：** $0、$1：当前组内的 CaptureResult。
**返回值与错误：** portIndex 小者优先。
**实现流程：** 外层 map 从当前分组 tuple 取出 value 并调用 sorted；本闭包返回 `$0.portIndex < $1.portIndex`。
**调用关系：** 直接调用者 Symbol_ID：`src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map#closure#closure($0)#callsite#var ordered = groups.map`；被调者为 Swift 标准库 `sorted(by:)`。
**状态与副作用：** 比较两个记录，不修改记录或外部状态。
**并发及生命周期：** 同步执行；不启动异步任务或持有独立资源。
**边界条件：** 相同索引视为相等。
**算法及性能：** 单次整数比较，O(1) 时间、O(1) 辅助空间；整体排序成本由 sorted(by:) 承担，本轮未重新量测。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map`；父 Symbol_ID：`src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map#closure#closure($0)#callsite#var ordered = groups.map`
**语法位置：** `var-ordered-groups-map-id-0-key-records-0-value-sorted`
**触发条件：** 外层 groups.map 正在构造一组的 records 字段时，由 sorted(by:) 比较组内候选记录。
**捕获值：** 无外部捕获；参数 `$0`、`$1` 均为当前组内的 CaptureResult。
**闭包输入输出：** 两个 CaptureResult → Bool，表示 `$0.portIndex < $1.portIndex`。
**闭包状态变化：** 无外部状态变更。

<a id="sym-capture-captureresult-orderedarchivegroups-by-closure-ordered-sort-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:).closure@ordered-sort#closure#closure($0, $1)#callsite#ordered.sort`
### CaptureResult.orderedArchiveGroups(_:by:).closure@ordered-sort（closure）
**所属类型：** `CaptureResult.orderedArchiveGroups(_:by:)`
**完整签名：** `closure($0, $1)`
**起止行：** 364–372
**访问级别：** public
**功能与设计目的：** 比较两个归档组优先级和日期。
**输入参数：** $0, $1
**返回值与错误：** 查 rank；相等按 startedAt、endedAt 降序。
**实现流程：** 查 rank；相等按 startedAt、endedAt 降序。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:)#method#public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 读取捕获 orderIndex。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 未配置 rank=-1；O(1) 比较。
**算法及性能：** 未配置 rank=-1；O(1) 比较。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.orderedArchiveGroups(_:by:)#method#public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]`
**语法位置：** `ordered-sort`
**触发条件：** 父实现体执行相应 map、filter、sort、contains 或 first(where:) 时。
**捕获值：** orderIndex。
**闭包输入输出：** $0, $1 → Void (implicit)。
**闭包状态变化：** 无外部状态变更。

<a id="sym-capture-captureresult-reportcandidates-port-selected-within-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.reportCandidates(_:port:selected:within:)#method#public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>) -> [CaptureResult]`
### CaptureResult.reportCandidates(_:port:selected:within:)（method）
**所属类型：** `CaptureResult`
**完整签名：** `public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>) -> [CaptureResult]`
**起止行：** 376–392
**访问级别：** public
**功能与设计目的：** 筛同设备、端口、日期窗重叠记录。
**输入参数：** _ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>
**返回值与错误：** selected.id 放优先数组；其余存记录与 ID；剩余按开始升序、ID 升序；优先项置前返回。
**实现流程：** selected.id 放优先数组；其余存记录与 ID；剩余按开始升序、ID 升序；优先项置前返回。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureReport.swift#CaptureReportPort.build(port:selectedRecord:records:window:)#method#public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.reportCandidates(_:port:selected:within:).closure@remaining-sort#closure#closure($0, $1)#callsite#remaining.sort
**状态与副作用：** 临时数组分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 窗口边界包含；O(n+k log k)。
**算法及性能：** 窗口边界包含；O(n+k log k)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-reportcandidates-port-selected-within-closure-remaining-sort-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.reportCandidates(_:port:selected:within:).closure@remaining-sort#closure#closure($0, $1)#callsite#remaining.sort`
### CaptureResult.reportCandidates(_:port:selected:within:).closure@remaining-sort（closure）
**所属类型：** `CaptureResult.reportCandidates(_:port:selected:within:)`
**完整签名：** `closure($0, $1)`
**起止行：** 387–390
**访问级别：** public
**功能与设计目的：** 排序非当前选中报告记录。
**输入参数：** $0, $1
**返回值与错误：** 先比 startedAt，时间相同再比 ID。
**实现流程：** 先比 startedAt，时间相同再比 ID。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.reportCandidates(_:port:selected:within:)#method#public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>) -> [CaptureResult]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 升序。
**算法及性能：** 升序。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.reportCandidates(_:port:selected:within:)#method#public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>) -> [CaptureResult]`
**语法位置：** `remaining-sort`
**触发条件：** 父实现体执行相应 map、filter、sort、contains 或 first(where:) 时。
**捕获值：** 无外部状态。
**闭包输入输出：** $0, $1 → Void (implicit)。
**闭包状态变化：** 无外部状态变更。

<a id="sym-capture-captureresult-devicelabel-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.deviceLabel#getter#public var deviceLabel: String { get }`
### CaptureResult.deviceLabel（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var deviceLabel: String { get }`
**起止行：** 402–406
**访问级别：** public
**功能与设计目的：** 组合设备名称与地址展示。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 无地址用旧记录提示；有非空名称拼接名称/地址；否则返回地址。
**实现流程：** 无地址用旧记录提示；有非空名称拼接名称/地址；否则返回地址。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串构造。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 兼容缺地址/名称。
**算法及性能：** 兼容缺地址/名称。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-init-portindex-startedat-endedat-stats-reason-firmware-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.init(portIndex:startedAt:endedAt:stats:reason:firmware:)#initializer#public init(portIndex: Int, startedAt: Date, endedAt: Date, stats: CaptureAccumulator, reason: CaptureEndReason, firmware: String?)`
### CaptureResult.init(portIndex:startedAt:endedAt:stats:reason:firmware:)（initializer）
**所属类型：** `CaptureResult`
**完整签名：** `public init(portIndex: Int, startedAt: Date, endedAt: Date, stats: CaptureAccumulator, reason: CaptureEndReason, firmware: String?)`
**起止行：** 408–417
**访问级别：** public
**功能与设计目的：** 保存端口、日期、统计、结束原因和固件。
**输入参数：** portIndex: Int, startedAt: Date, endedAt: Date, stats: CaptureAccumulator, reason: CaptureEndReason, firmware: String?
**返回值与错误：** 设置 portIndex；由 PortData.portName 推导 portName；赋其他字段。
**实现流程：** 设置 portIndex；由 PortData.portName 推导 portName；赋其他字段。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#PortData.portName(_:)#method#public static func portName(_ index: Int) -> String
**状态与副作用：** 初始化记录。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 日期类型 Date；不检查时间顺序。
**算法及性能：** 日期类型 Date；不检查时间顺序。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-totalseconds-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.totalSeconds#getter#public var totalSeconds: Double { get }`
### CaptureResult.totalSeconds（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var totalSeconds: Double { get }`
**起止行：** 419–419
**访问级别：** public
**功能与设计目的：** 计算端到端采集秒数。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** endedAt.timeIntervalSince(startedAt)。
**实现流程：** endedAt.timeIntervalSince(startedAt)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位秒；不裁剪负值。
**算法及性能：** 单位秒；不裁剪负值。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-activeseconds-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.activeSeconds#getter#public var activeSeconds: Double { get }`
### CaptureResult.activeSeconds（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var activeSeconds: Double { get }`
**起止行：** 422–424
**访问级别：** public
**功能与设计目的：** 返回统计中的有效带载秒数。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 透传 stats.effectiveSeconds。
**实现流程：** 透传 stats.effectiveSeconds。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位秒。
**算法及性能：** 单位秒。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-averagevoltagetext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.averageVoltageText#getter#public var averageVoltageText: String { get }`
### CaptureResult.averageVoltageText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var averageVoltageText: String { get }`
**起止行：** 427–429
**访问级别：** public
**功能与设计目的：** 格式化平均电压。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** >0.05 V 输出两位小数，否则“—”。
**实现流程：** >0.05 V 输出两位小数，否则“—”。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 V。
**算法及性能：** 单位 V。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-peakvoltagetext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.peakVoltageText#getter#public var peakVoltageText: String { get }`
### CaptureResult.peakVoltageText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var peakVoltageText: String { get }`
**起止行：** 431–434
**访问级别：** public
**功能与设计目的：** 格式化最大电压。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** maxVoltage nil 为“—”，否则两位小数。
**实现流程：** maxVoltage nil 为“—”，否则两位小数。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 原值单位 V。
**算法及性能：** 原值单位 V。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-peakcurrenttext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.peakCurrentText#getter#public var peakCurrentText: String { get }`
### CaptureResult.peakCurrentText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var peakCurrentText: String { get }`
**起止行：** 436–438
**访问级别：** public
**功能与设计目的：** 格式化最大电流。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** >0.005 A 输出两位小数，否则“—”。
**实现流程：** >0.005 A 输出两位小数，否则“—”。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 A。
**算法及性能：** 单位 A。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-averagecurrenttext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.averageCurrentText#getter#public var averageCurrentText: String { get }`
### CaptureResult.averageCurrentText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var averageCurrentText: String { get }`
**起止行：** 440–442
**访问级别：** public
**功能与设计目的：** 格式化平均电流。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** >0.005 A 输出两位小数，否则“—”。
**实现流程：** >0.005 A 输出两位小数，否则“—”。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 A。
**算法及性能：** 单位 A。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-spansrails-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.spansRails#getter#public var spansRails: Bool { get }`
### CaptureResult.spansRails（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var spansRails: Bool { get }`
**起止行：** 445–448
**访问级别：** public
**功能与设计目的：** 判断电压范围差是否至少 0.3 V。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 要求 min/max 均存在，再比较绝对差。
**实现流程：** 要求 min/max 均存在，再比较绝对差。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 缺任一范围 false。
**算法及性能：** 缺任一范围 false。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-voltagedetailtext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.voltageDetailText#getter#public var voltageDetailText: String { get }`
### CaptureResult.voltageDetailText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var voltageDetailText: String { get }`
**起止行：** 450–453
**访问级别：** public
**功能与设计目的：** 格式化最低与最大电压。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 无范围“—”；有值时输出两位小数及最大值。
**实现流程：** 无范围“—”；有值时输出两位小数及最大值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 V。
**算法及性能：** 单位 V。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-currentdetailtext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.currentDetailText#getter#public var currentDetailText: String { get }`
### CaptureResult.currentDetailText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var currentDetailText: String { get }`
**起止行：** 455–458
**访问级别：** public
**功能与设计目的：** 格式化平均/最大电流。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** peakCurrent≤0.005 A 返回“—”；否则输出两位小数。
**实现流程：** peakCurrent≤0.005 A 返回“—”；否则输出两位小数。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 A。
**算法及性能：** 单位 A。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-energytext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.energyText#getter#public var energyText: String { get }`
### CaptureResult.energyText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var energyText: String { get }`
**起止行：** 460–460
**访问级别：** public
**功能与设计目的：** 格式化累计能量。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** stats.energyWh 两位小数。
**实现流程：** stats.energyWh 两位小数。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 Wh。
**算法及性能：** 单位 Wh。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-outputchargetext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.outputChargeText#getter#public var outputChargeText: String { get }`
### CaptureResult.outputChargeText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var outputChargeText: String { get }`
**起止行：** 461–461
**访问级别：** public
**功能与设计目的：** 格式化输出电量。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** stats.outputChargeMAh 三位小数。
**实现流程：** stats.outputChargeMAh 三位小数。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 mAh。
**算法及性能：** 单位 mAh。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-containssharedchannel-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.containsSharedChannel#getter#public var containsSharedChannel: Bool { get }`
### CaptureResult.containsSharedChannel（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var containsSharedChannel: Bool { get }`
**起止行：** 462–462
**访问级别：** public
**功能与设计目的：** 透传共享通道标记。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 返回 stats.containsSharedChannel。
**实现流程：** 返回 stats.containsSharedChannel。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 无。
**算法及性能：** 无。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-measurementname-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.measurementName#getter#public var measurementName: String { get }`
### CaptureResult.measurementName（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var measurementName: String { get }`
**起止行：** 463–463
**访问级别：** public
**功能与设计目的：** 选择报告测量名称。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 含共享通道用 mergedPairName，否则 portName。
**实现流程：** 含共享通道用 mergedPairName，否则 portName。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 共享通道不能拆成单口值。
**算法及性能：** 共享通道不能拆成单口值。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-averagetext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.averageText#getter#public var averageText: String { get }`
### CaptureResult.averageText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var averageText: String { get }`
**起止行：** 464–464
**访问级别：** public
**功能与设计目的：** 格式化平均功率。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** stats.averagePower 一位小数。
**实现流程：** stats.averagePower 一位小数。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 W。
**算法及性能：** 单位 W。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-peaktext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.peakText#getter#public var peakText: String { get }`
### CaptureResult.peakText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var peakText: String { get }`
**起止行：** 465–465
**访问级别：** public
**功能与设计目的：** 格式化峰值功率。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** stats.peakPower 一位小数。
**实现流程：** stats.peakPower 一位小数。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 W。
**算法及性能：** 单位 W。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-voltagetext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.voltageText#getter#public var voltageText: String { get }`
### CaptureResult.voltageText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var voltageText: String { get }`
**起止行：** 467–471
**访问级别：** public
**功能与设计目的：** 格式化电压区间。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 无范围“—”；差<0.15 V 显示最高值，否则低–高。
**实现流程：** 无范围“—”；差<0.15 V 显示最高值，否则低–高。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 单位 V。
**算法及性能：** 单位 V。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-duration-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.duration(_:)#method#public static func duration(_ seconds: Double) -> String`
### CaptureResult.duration(_:)（method）
**所属类型：** `CaptureResult`
**完整签名：** `public static func duration(_ seconds: Double) -> String`
**起止行：** 474–483
**访问级别：** public
**功能与设计目的：** 把秒数格式化为中文时长。
**输入参数：** _ seconds: Double
**返回值与错误：** 四舍五入并截负值为零；依次按秒、分钟/秒、小时/分钟输出。
**实现流程：** 四舍五入并截负值为零；依次按秒、分钟/秒、小时/分钟输出。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.activeDurationText#getter#public var activeDurationText: String { get }；src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.totalDurationText#getter#public var totalDurationText: String { get }；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.captureHeadline#getter#var captureHeadline: String? { get }；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 字符串构造。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 小时级舍弃剩余秒；输入单位秒。
**算法及性能：** 小时级舍弃剩余秒；输入单位秒。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testResultFormatting::func testResultFormatting()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-activedurationtext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.activeDurationText#getter#public var activeDurationText: String { get }`
### CaptureResult.activeDurationText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var activeDurationText: String { get }`
**起止行：** 485–485
**访问级别：** public
**功能与设计目的：** 格式化有效带载时长。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 调用 duration(activeSeconds)。
**实现流程：** 调用 duration(activeSeconds)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.duration(_:)#method#public static func duration(_ seconds: Double) -> String
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 输出文案沿用 duration。
**算法及性能：** 输出文案沿用 duration。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-totaldurationtext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.totalDurationText#getter#public var totalDurationText: String { get }`
### CaptureResult.totalDurationText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var totalDurationText: String { get }`
**起止行：** 486–486
**访问级别：** public
**功能与设计目的：** 格式化总时长。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 调用 duration(totalSeconds)。
**实现流程：** 调用 duration(totalSeconds)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.duration(_:)#method#public static func duration(_ seconds: Double) -> String
**状态与副作用：** 字符串分配。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 输出文案沿用 duration。
**算法及性能：** 输出文案沿用 duration。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-defaultfilename-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.defaultFileName#getter#public var defaultFileName: String { get }`
### CaptureResult.defaultFileName（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var defaultFileName: String { get }`
**起止行：** 490–500
**访问级别：** public
**功能与设计目的：** 生成默认 CSV 文件名。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 选择端口名或 P+索引；替换非法字符；按当前时区格式化开始时间；拼 app 名和扩展名。
**实现流程：** 选择端口名或 P+索引；替换非法字符；按当前时区格式化开始时间；拼 app 名和扩展名。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建 DateFormatter 与字符串。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 同秒同端口可重名；日期格式 yyyyMMdd-HHmmss。
**算法及性能：** 同秒同端口可重名；日期格式 yyyyMMdd-HHmmss。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-csvtext-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.csvText()#method#public func csvText() -> String`
### CaptureResult.csvText()（method）
**所属类型：** `CaptureResult`
**完整签名：** `public func csvText() -> String`
**起止行：** 507–520
**访问级别：** public
**功能与设计目的：** 将 samples 编成固定格式 CSV 文本。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 嵌套 num 用 POSIX locale；写表头；按顺序写相对秒、V、A、W、live；行尾 CRLF。
**实现流程：** 嵌套 num 用 POSIX locale；写表头；按顺序写相对秒、V、A、W、live；行尾 CRLF。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配 String；不直接落盘。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 精度固定 1/2/3/2 位；O(n) 输出大小。
**算法及性能：** 精度固定 1/2/3/2 位；O(n) 输出大小。
**需求及验证证据：** 需求编号：R-11；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/CaptureTests.swift::CaptureTests::testCsvExport::func testCsvExport()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-capture-captureresult-csvtext-num-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.csvText().num(_:_:)#nested_function#func num(_ v: Double, _ digits: Int) -> String`
### CaptureResult.csvText().num(_:_:)（nested_function）
**所属类型：** `CaptureResult.csvText()`
**完整签名：** `func num(_ v: Double, _ digits: Int) -> String`
**起止行：** 508–510
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 按小数位数格式化 Double。
**输入参数：** _ v: Double, _ digits: Int
**返回值与错误：** String(format:) 指定 POSIX locale 和 digits。
**实现流程：** String(format:) 指定 POSIX locale 和 digits。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.csvText()#method#public func csvText() -> String；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 返回文本。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** digits 由父函数固定传入。
**算法及性能：** digits 由父函数固定传入。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.csvText()#method#public func csvText() -> String`
**语法位置：** `num(_:_:)`
**触发条件：** 父函数执行对应局部步骤时。
**捕获值：** 父函数当前样本、格式参数或演示 seed。
**闭包输入输出：** 按局部函数签名接收参数并返回其声明类型。
**闭包状态变化：** 仅更新父函数局部格式化/累积/随机状态。

<a id="sym-capture-captureresult-summarytext-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/Capture.swift#CaptureResult.summaryText#getter#public var summaryText: String { get }`
### CaptureResult.summaryText（getter）
**所属类型：** `CaptureResult`
**完整签名：** `public var summaryText: String { get }`
**起止行：** 523–538
**访问级别：** public
**功能与设计目的：** 生成可复制采集摘要。
**输入参数：** 无显式参数；读取 self 的样本/统计状态
**返回值与错误：** 按顺序加入设备、Wh/mAh、可选共享提示、平均/峰值、电压/电流、时长、换档、采样、结束原因并以换行拼接。
**实现流程：** 按顺序加入设备、Wh/mAh、可选共享提示、平均/峰值、电压/电流、时长、换档、采样、结束原因并以换行拼接。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配行数组与字符串。
**并发及生命周期：** 同步 Sendable 值计算；mutating 实现只修改调用方持有的值。
**边界条件：** 共享提示仅在 containsSharedChannel 时加入。
**算法及性能：** 共享提示仅在 containsSharedChannel 时加入。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
