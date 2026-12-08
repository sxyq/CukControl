# PowerHistory.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/History/PowerHistory.swift`

## 类型与属性

| 类型 | 属性与常量 |
| --- | --- |
| `PowerPoint` | `t`, `watts`, `samples`, `mergedOwner` |
| `PowerChartReading.ID` | `port`, `time` |
| `PowerChartReading` | `port`, `time`, `value`, `segment`, `id`, `series` |
| `PowerChartProjection` | `points`, `readings`, `maxima`, `hasSharedHistory`, `now` |
| `PowerHistory` | `capacity=1800`, `minStep=0.4`, `points`, `firstPoint`, `lastT`, `lastReadAt`, `revision`, `now`, `count`, `latestTime`, `contentRevision`, `storageCount` |
| `PowerChartProjectionCache.Key` | `deviceID`, `contentRevision`, `historyCount`, `latestTime`, `seconds`, `second` |
| `PowerChartProjectionCache` | 私有单项 `entry`，保存 Key 与 PowerChartProjection |

PowerPoint 的 `t` 使用 systemUptime 单调秒；`watts` 缺值为负数，`samples` 缺值为 nil。PowerHistory 只保留最多 1800 点，短于 0.4 秒的相邻快照节流。

## 实现体

<a id="sym-powerhistory-powerpoint-init-t-watts-samples-mergedowner-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.init(t:watts:samples:mergedOwner:)#initializer#public init(t: Double, watts: [Double], samples: [CaptureSample?] = [], mergedOwner: Int? = nil)`
### PowerPoint.init(t:watts:samples:mergedOwner:)（initializer）
**所属类型：** `PowerPoint`
**完整签名：** `public init(t: Double, watts: [Double], samples: [CaptureSample?] = [], mergedOwner: Int? = nil)`
**起止行：** 15–20
**访问级别：** public
**功能与设计目的：** 保存时间、四路瓦数和可选样本。
**输入参数：** t: Double, watts: [Double], samples: [CaptureSample?] = [], mergedOwner: Int? = nil
**返回值与错误：** 逐项赋值。
**实现流程：** 逐项赋值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 构造值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 时间单调秒；缺失用负瓦数/nil。
**算法及性能：** 时间单调秒；缺失用负瓦数/nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerpoint-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.at(_:)#method#public func at(_ index: Int) -> Double`
### PowerPoint.at(_:)（method）
**所属类型：** `PowerPoint`
**完整签名：** `public func at(_ index: Int) -> Double`
**起止行：** 23–25
**访问级别：** public
**功能与设计目的：** 安全读取瓦数。
**输入参数：** _ index: Int
**返回值与错误：** index 有效取值，否则 -1。
**实现流程：** index 有效取值，否则 -1。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 0…3 为四口索引；负瓦数作断点。
**算法及性能：** 0…3 为四口索引；负瓦数作断点。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testClockGoingBackwardsClears::func testClockGoingBackwardsClears()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testCapacityDropsOldest::func testCapacityDropsOldest()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testSnapshotWindow::func testSnapshotWindow()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testDemo::func testDemo()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerpoint-sample-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.sample(at:)#method#public func sample(at index: Int) -> CaptureSample?`
### PowerPoint.sample(at:)（method）
**所属类型：** `PowerPoint`
**完整签名：** `public func sample(at index: Int) -> CaptureSample?`
**起止行：** 27–29
**访问级别：** public
**功能与设计目的：** 安全读取原始样本。
**输入参数：** at index: Int
**返回值与错误：** 索引在 samples.indices 内才返回。
**实现流程：** 索引在 samples.indices 内才返回。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.current(at:)#method#public func current(at index: Int) -> Double；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.hasMeasuredInterval(at:since:)#method#public func hasMeasuredInterval(at index: Int, since previous: PowerPoint) -> Bool；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.voltage(at:)#method#public func voltage(at index: Int) -> Double；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 越界 nil。
**算法及性能：** 越界 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerpoint-voltage-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.voltage(at:)#method#public func voltage(at index: Int) -> Double`
### PowerPoint.voltage(at:)（method）
**所属类型：** `PowerPoint`
**完整签名：** `public func voltage(at index: Int) -> Double`
**起止行：** 31–31
**访问级别：** public
**功能与设计目的：** 读取样本电压或缺测哨值。
**输入参数：** at index: Int
**返回值与错误：** sample(at:) 后取 voltage，否则 -1。
**实现流程：** sample(at:) 后取 voltage，否则 -1。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.sample(at:)#method#public func sample(at index: Int) -> CaptureSample?
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 单位 V。
**算法及性能：** 单位 V。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerpoint-current-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.current(at:)#method#public func current(at index: Int) -> Double`
### PowerPoint.current(at:)（method）
**所属类型：** `PowerPoint`
**完整签名：** `public func current(at index: Int) -> Double`
**起止行：** 32–32
**访问级别：** public
**功能与设计目的：** 读取样本电流或缺测哨值。
**输入参数：** at index: Int
**返回值与错误：** sample(at:) 后取 current，否则 -1。
**实现流程：** sample(at:) 后取 current，否则 -1。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.sample(at:)#method#public func sample(at index: Int) -> CaptureSample?
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 单位 A。
**算法及性能：** 单位 A。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerpoint-hasmeasuredinterval-at-since-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.hasMeasuredInterval(at:since:)#method#public func hasMeasuredInterval(at index: Int, since previous: PowerPoint) -> Bool`
### PowerPoint.hasMeasuredInterval(at:since:)（method）
**所属类型：** `PowerPoint`
**完整签名：** `public func hasMeasuredInterval(at index: Int, since previous: PowerPoint) -> Bool`
**起止行：** 35–38
**访问级别：** public
**功能与设计目的：** 判定两时刻样本可否积分。
**输入参数：** at index: Int, since previous: PowerPoint
**返回值与错误：** 两端样本存在后调用 integral(maximumGap: infinity)。
**实现流程：** 两端样本存在后调用 integral(maximumGap: infinity)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerPoint.sample(at:)#method#public func sample(at index: Int) -> CaptureSample?
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 积分约束仍由 CaptureSample 执行。
**算法及性能：** 积分约束仍由 CaptureSample 执行。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerchartreading-id-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerChartReading.id#getter#public var id: ID { get }`
### PowerChartReading.id（getter）
**所属类型：** `PowerChartReading`
**完整签名：** `public var id: ID { get }`
**起止行：** 51–51
**访问级别：** public
**功能与设计目的：** 组合端口和时间作标识。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** 返回 ID(port,time)。
**实现流程：** 返回 ID(port,time)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 构造值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 时间为 uptime 秒。
**算法及性能：** 时间为 uptime 秒。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerchartreading-series-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerChartReading.series#getter#public var series: Int { get }`
### PowerChartReading.series（getter）
**所属类型：** `PowerChartReading`
**完整签名：** `public var series: Int { get }`
**起止行：** 53–53
**访问级别：** public
**功能与设计目的：** 把端口与 segment 编成整数系列。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** port*(capacity*2+1)+segment。
**实现流程：** port*(capacity*2+1)+segment。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 常数计算。
**算法及性能：** 常数计算。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.init()#initializer#public init()`
### PowerHistory.init()（initializer）
**所属类型：** `PowerHistory`
**完整签名：** `public init()`
**起止行：** 80–80
**访问级别：** public
**功能与设计目的：** 建立空历史。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** 使用字段默认值。
**实现流程：** 使用字段默认值。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 初始化值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** lastT 为负无穷。
**算法及性能：** lastT 为负无穷。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-now-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.now#getter#public static var now: Double { get }`
### PowerHistory.now（getter）
**所属类型：** `PowerHistory`
**完整签名：** `public static var now: Double { get }`
**起止行：** 83–83
**访问级别：** public
**功能与设计目的：** 读取当前系统单调时钟。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** ProcessInfo.systemUptime。
**实现流程：** ProcessInfo.systemUptime。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只读系统值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 单位秒。
**算法及性能：** 单位秒。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testDemo::func testDemo()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-count-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.count#getter#public var count: Int { get }`
### PowerHistory.count（getter）
**所属类型：** `PowerHistory`
**完整签名：** `public var count: Int { get }`
**起止行：** 85–85
**访问级别：** public
**功能与设计目的：** 返回有效保留点数。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** points.count-firstPoint。
**实现流程：** points.count-firstPoint。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 排除逻辑淘汰前缀。
**算法及性能：** 排除逻辑淘汰前缀。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testCapacityDropsOldest::func testCapacityDropsOldest()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testDemo::func testDemo()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-latesttime-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.latestTime#getter#public var latestTime: Double? { get }`
### PowerHistory.latestTime（getter）
**所属类型：** `PowerHistory`
**完整签名：** `public var latestTime: Double? { get }`
**起止行：** 86–86
**访问级别：** public
**功能与设计目的：** 返回末点时间。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** points.last?.t。
**实现流程：** points.last?.t。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 空时 nil。
**算法及性能：** 空时 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-contentrevision-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.contentRevision#getter#var contentRevision: UUID { get }`
### PowerHistory.contentRevision（getter）
**所属类型：** `PowerHistory`
**完整签名：** `var contentRevision: UUID { get }`
**起止行：** 87–87
**访问级别：** internal（未显式声明）
**功能与设计目的：** 读取内容 UUID。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** 返回 revision。
**实现流程：** 返回 revision。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 内部访问。
**算法及性能：** 内部访问。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-storagecount-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.storageCount#getter#var storageCount: Int { get }`
### PowerHistory.storageCount（getter）
**所属类型：** `PowerHistory`
**完整签名：** `var storageCount: Int { get }`
**起止行：** 88–88
**访问级别：** internal（未显式声明）
**功能与设计目的：** 返回数组底层元素数。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** points.count。
**实现流程：** points.count。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 包含未物理删除的前缀。
**算法及性能：** 包含未物理删除的前缀。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-clear-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.clear()#method#public mutating func clear()`
### PowerHistory.clear()（method）
**所属类型：** `PowerHistory`
**完整签名：** `public mutating func clear()`
**起止行：** 90–96
**访问级别：** public
**功能与设计目的：** 清空点并重置状态。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** 保留数组容量清理；firstPoint=0；lastT 负无穷；重置四口 lastReadAt；更换 revision。
**实现流程：** 保留数组容量清理；firstPoint=0；lastT 负无穷；重置四口 lastReadAt；更换 revision。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** mutating 修改所有历史状态。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 保留容量。
**算法及性能：** 保留容量。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testClockGoingBackwardsClears::func testClockGoingBackwardsClears()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-add-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, maximumGap: Double = .infinity)`
### PowerHistory.add(_:maximumGap:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public mutating func add(_ snap: DeviceSnapshot, maximumGap: Double = .infinity)`
**起止行：** 99–101
**访问级别：** public
**功能与设计目的：** 以当前 uptime 秒和给定 gap 添加快照。
**输入参数：** _ snap: DeviceSnapshot, maximumGap: Double = .infinity
**返回值与错误：** 转调 add(_:at:maximumGap:) 并传 Self.now。
**实现流程：** 转调 add(_:at:maximumGap:) 并传 Self.now。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)
**状态与副作用：** mutating 更新历史。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 当前时间来自单调时钟。
**算法及性能：** 当前时间来自单调时钟。
**需求及验证证据：** 需求编号：R-05；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)`
### PowerHistory.add(_:at:maximumGap:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)`
**起止行：** 104–135
**访问级别：** public
**功能与设计目的：** 转成四口样本并维护 1800 点上限。
**输入参数：** _ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity
**返回值与错误：** 时钟回退先清空；断线边界不节流；其他间隔<0.4 秒跳过；逐口取新鲜有效槽并记 sampledAt；追加缺值=-1 的 PowerPoint；更新 revision；淘汰最旧点并必要时压缩数组；更新 lastT。
**实现流程：** 时钟回退先清空；断线边界不节流；其他间隔<0.4 秒跳过；逐口取新鲜有效槽并记 sampledAt；追加缺值=-1 的 PowerPoint；更新 revision；淘汰最旧点并必要时压缩数组；更新 lastT。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, maximumGap: Double = .infinity)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-connectionboundary-snap-connected-points-last-watts-allsatisfy#closure#closure($0)#callsite#let connectionBoundary = !snap.connected || points.last?.watts.allSatisfy；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map#closure#closure(index)#callsite#let samples: [CaptureSample?] = (0..<4).map；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@points-append-powerpoint-t-t-watts-samples-map#closure#closure($0)#callsite#points.append(PowerPoint(t: t, watts: samples.map；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.clear()#method#public mutating func clear()
**状态与副作用：** mutating points、lastReadAt、revision、lastT。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 时间秒；重复 sampledAt 不生成有效样本。
**算法及性能：** 时间秒；重复 sampledAt 不生成有效样本。
**需求及验证证据：** 需求编号：R-05；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testClockGoingBackwardsClears::func testClockGoingBackwardsClears()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testCapacityDropsOldest::func testCapacityDropsOldest()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testSnapshotWindow::func testSnapshotWindow()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-connectionboundary-snap-connected-points-last-watts-allsatisfy-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-connectionboundary-snap-connected-points-last-watts-allsatisfy#closure#closure($0)#callsite#let connectionBoundary = !snap.connected || points.last?.watts.allSatisfy`
### PowerHistory.add(_:at:maximumGap:).closure@let-connectionboundary-snap-connected-points-last-watts-allsatisfy（closure）
**所属类型：** `PowerHistory.add(_:at:maximumGap:)`
**完整签名：** `closure($0)`
**起止行：** 110–110
**访问级别：** public
**功能与设计目的：** 识别上一点是否四路均无数据。
**输入参数：** $0
**返回值与错误：** allSatisfy 判断 watts<0。
**实现流程：** allSatisfy 判断 watts<0。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 空数组语义为 true。
**算法及性能：** 空数组语义为 true。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testClockGoingBackwardsClears::func testClockGoingBackwardsClears()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)`
**语法位置：** `let-connectionboundary-snap-connected-points-last-watts-allsatisfy`
**触发条件：** 父实现体执行对应 map/contains/first(where:) 调用时。
**捕获值：** 无外部状态。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 无外部状态变化。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-samples-capturesample-0-4-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map#closure#closure(index)#callsite#let samples: [CaptureSample?] = (0..<4).map`
### PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map（closure）
**所属类型：** `PowerHistory.add(_:at:maximumGap:)`
**完整签名：** `closure(index)`
**起止行：** 112–123
**访问级别：** public
**功能与设计目的：** 把四个端口索引映射为可选 CaptureSample。
**输入参数：** index
**返回值与错误：** 检查连接、槽位、数据、合并乘客和新 sampledAt；记录 lastReadAt；按快照时差造样本并设置 maximumInterval。
**实现流程：** 检查连接、槽位、数据、合并乘客和新 sampledAt；记录 lastReadAt；按快照时差造样本并设置 maximumInterval。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map.closure@let-slot-snap-ports-first-where#closure#closure($0)#callsite#let slot = snap.ports.first(where:
**状态与副作用：** 修改 mutating lastReadAt。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 任一条件未满足返回 nil；固定四项。
**算法及性能：** 任一条件未满足返回 nil；固定四项。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)`
**语法位置：** `let-samples-capturesample-0-4-map`
**触发条件：** 父实现体执行对应 map/contains/first(where:) 调用时。
**捕获值：** snapshot、t、maximumGap 与 lastReadAt。
**闭包输入输出：** index → Void (implicit)。
**闭包状态变化：** 更新 lastReadAt。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-samples-capturesample-0-4-map-closure-let-slot-snap-ports-first-where-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map.closure@let-slot-snap-ports-first-where#closure#closure($0)#callsite#let slot = snap.ports.first(where:`
### PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map.closure@let-slot-snap-ports-first-where（closure）
**所属类型：** `PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map`
**完整签名：** `closure($0)`
**起止行：** 114–114
**访问级别：** public
**功能与设计目的：** 在 ports 中找 index+1 的槽位。
**输入参数：** $0
**返回值与错误：** 比较 slot.index。
**实现流程：** 比较 slot.index。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map#closure#closure(index)#callsite#let samples: [CaptureSample?] = (0..<4).map；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** first(where:) 首匹配。
**算法及性能：** first(where:) 首匹配。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map#closure#closure(index)#callsite#let samples: [CaptureSample?] = (0..<4).map`
**语法位置：** `let-samples-capturesample-0-4-map.closure@let-slot-snap-ports-first-where`
**触发条件：** 父实现体执行对应 map/contains/first(where:) 调用时。
**捕获值：** snapshot、t、maximumGap 与 lastReadAt。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 更新 lastReadAt。

<a id="sym-powerhistory-powerhistory-add-at-maximumgap-closure-points-append-powerpoint-t-t-watts-samples-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:).closure@points-append-powerpoint-t-t-watts-samples-map#closure#closure($0)#callsite#points.append(PowerPoint(t: t, watts: samples.map`
### PowerHistory.add(_:at:maximumGap:).closure@points-append-powerpoint-t-t-watts-samples-map（closure）
**所属类型：** `PowerHistory.add(_:at:maximumGap:)`
**完整签名：** `closure($0)`
**起止行：** 124–124
**访问级别：** public
**功能与设计目的：** 提取每口瓦数或缺测 -1。
**输入参数：** $0
**返回值与错误：** 可选 sample 存在取 power，否则 -1。
**实现流程：** 可选 sample 存在取 power，否则 -1。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 四个元素。
**算法及性能：** 四个元素。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.add(_:at:maximumGap:)#method#public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)`
**语法位置：** `points-append-powerpoint-t-t-watts-samples-map`
**触发条件：** 父实现体执行对应 map/contains/first(where:) 调用时。
**捕获值：** 无外部状态。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 无外部状态变化。

<a id="sym-powerhistory-powerhistory-snapshot-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.snapshot(_:at:)#method#public func snapshot(_ windowSeconds: Double, at now: Double? = nil) -> [PowerPoint]`
### PowerHistory.snapshot(_:at:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public func snapshot(_ windowSeconds: Double, at now: Double? = nil) -> [PowerPoint]`
**起止行：** 138–147
**访问级别：** public
**功能与设计目的：** 返回指定时间窗内的历史点。
**输入参数：** _ windowSeconds: Double, at now: Double? = nil
**返回值与错误：** 窗口至少 1 秒；二分找下界并复制后缀。
**实现流程：** 窗口至少 1 秒；二分找下界并复制后缀。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:)#method#public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 分配结果数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 只覆盖 firstPoint 之后保留区。
**算法及性能：** 只覆盖 firstPoint 之后保留区。
**需求及验证证据：** 需求编号：R-10；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testMinStepThrottles::func testMinStepThrottles()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testClockGoingBackwardsClears::func testClockGoingBackwardsClears()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testBreaksAreNegative::func testBreaksAreNegative()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testCapacityDropsOldest::func testCapacityDropsOldest()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testSnapshotWindow::func testSnapshotWindow()`；`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testDemo::func testDemo()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-statistics-port-in-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.statistics(port:in:maximumGap:)#method#public func statistics(port: Int, in range: ClosedRange<Double>? = nil, maximumGap: Double = .infinity) -> CaptureStatistics`
### PowerHistory.statistics(port:in:maximumGap:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public func statistics(port: Int, in range: ClosedRange<Double>? = nil, maximumGap: Double = .infinity) -> CaptureStatistics`
**起止行：** 151–154
**访问级别：** public
**功能与设计目的：** 计算单口统计量。
**输入参数：** port: Int, in range: ClosedRange<Double>? = nil, maximumGap: Double = .infinity
**返回值与错误：** portSamples 后构造 CaptureStatistics。
**实现流程：** portSamples 后构造 CaptureStatistics。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:)#method#private func portSamples(_ port: Int) -> [CaptureSample]
**状态与副作用：** 分配统计结果。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 非法端口通过缺样本处理。
**算法及性能：** 非法端口通过缺样本处理。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-chartoutput-port-windowstart-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartOutput(port:windowStart:maximumGap:)#method#public func chartOutput(port: Int, windowStart: Double, maximumGap: Double = .infinity) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double)`
### PowerHistory.chartOutput(port:windowStart:maximumGap:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public func chartOutput(port: Int, windowStart: Double, maximumGap: Double = .infinity) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double)`
**起止行：** 156–190
**访问级别：** public
**功能与设计目的：** 生成累计输出点及窗口起点 baseline。
**输入参数：** port: Int, windowStart: Double, maximumGap: Double = .infinity) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double
**返回值与错误：** 提取样本并累计；乱序数据线性求窗前积分；有序数据二分定位并切割跨窗区间。
**实现流程：** 提取样本并累计；乱序数据线性求窗前积分；有序数据二分定位并切割跨窗区间。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:)#method#public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:)#method#private func portSamples(_ port: Int) -> [CaptureSample]
**状态与副作用：** 分配样本/累计点。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** Wh/mAh；只处理内存历史。
**算法及性能：** Wh/mAh；只处理内存历史。
**需求及验证证据：** 需求编号：R-10；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-chartprojection-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:)#method#public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection`
### PowerHistory.chartProjection(_:at:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection`
**起止行：** 192–233
**访问级别：** public
**功能与设计目的：** 生成四端口五指标图表投影。
**输入参数：** _ windowSeconds: Double, at now: Double? = nil
**返回值与错误：** 建立窗口点；逐端口构造 W/V/A readings、分段和 maxima；取 Wh/mAh 累计值并减窗口 baseline；记录共享状态。
**实现流程：** 建立窗口点；逐端口构造 W/V/A readings、分段和 maxima；取 Wh/mAh 累计值并减窗口 baseline；记录共享状态。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartOutput(port:windowStart:maximumGap:)#method#public func chartOutput(port: Int, windowStart: Double, maximumGap: Double = .infinity) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double)；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:).closure@hassharedhistory-points-contains#closure#closure($0)#callsite#hasSharedHistory: points.contains；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.snapshot(_:at:)#method#public func snapshot(_ windowSeconds: Double, at now: Double? = nil) -> [PowerPoint]
**状态与副作用：** 分配多层数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 窗口至少 1 秒；缺测切段。
**算法及性能：** 窗口至少 1 秒；缺测切段。
**需求及验证证据：** 需求编号：R-10；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-chartprojection-at-closure-hassharedhistory-points-contains-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:).closure@hassharedhistory-points-contains#closure#closure($0)#callsite#hasSharedHistory: points.contains`
### PowerHistory.chartProjection(_:at:).closure@hassharedhistory-points-contains（closure）
**所属类型：** `PowerHistory.chartProjection(_:at:)`
**完整签名：** `closure($0)`
**起止行：** 232–232
**访问级别：** public
**功能与设计目的：** 判断投影点是否含共享 owner。
**输入参数：** $0
**返回值与错误：** mergedOwner 非 nil 即命中。
**实现流程：** mergedOwner 非 nil 即命中。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:)#method#public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** contains 首次命中停止。
**算法及性能：** contains 首次命中停止。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartProjection(_:at:)#method#public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection`
**语法位置：** `hassharedhistory-points-contains`
**触发条件：** 父实现体执行对应 map/contains/first(where:) 调用时。
**捕获值：** 无外部状态。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 无外部状态变化。

<a id="sym-powerhistory-powerhistory-cumulativeoutput-port-maximumgap-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.cumulativeOutput(port:maximumGap:)#method#public func cumulativeOutput(port: Int, maximumGap: Double = .infinity) -> [CaptureOutputPoint]`
### PowerHistory.cumulativeOutput(port:maximumGap:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public func cumulativeOutput(port: Int, maximumGap: Double = .infinity) -> [CaptureOutputPoint]`
**起止行：** 235–237
**访问级别：** public
**功能与设计目的：** 生成某端口全保留区间累计点。
**输入参数：** port: Int, maximumGap: Double = .infinity
**返回值与错误：** portSamples 后调用 accumulating。
**实现流程：** portSamples 后调用 accumulating。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:)#method#private func portSamples(_ port: Int) -> [CaptureSample]
**状态与副作用：** 分配数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 历史窗口有界。
**算法及性能：** 历史窗口有界。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-portsamples-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:)#method#private func portSamples(_ port: Int) -> [CaptureSample]`
### PowerHistory.portSamples(_:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `private func portSamples(_ port: Int) -> [CaptureSample]`
**起止行：** 239–243
**访问级别：** private
**功能与设计目的：** 抽取某端口样本并保留缺测断点。
**输入参数：** _ port: Int
**返回值与错误：** 遍历 points[firstPoint...]；缺失则构造负值 live=false 样本。
**实现流程：** 遍历 points[firstPoint...]；缺失则构造负值 live=false 样本。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.chartOutput(port:windowStart:maximumGap:)#method#public func chartOutput(port: Int, windowStart: Double, maximumGap: Double = .infinity) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double)；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.cumulativeOutput(port:maximumGap:)#method#public func cumulativeOutput(port: Int, maximumGap: Double = .infinity) -> [CaptureOutputPoint]；src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.statistics(port:in:maximumGap:)#method#public func statistics(port: Int, in range: ClosedRange<Double>? = nil, maximumGap: Double = .infinity) -> CaptureStatistics；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:).closure@points-firstpoint-map#closure#closure(point)#callsite#points[firstPoint...].map
**状态与副作用：** 分配数组。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 缺测不补为 0；O(n)。
**算法及性能：** 缺测不补为 0；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-portsamples-closure-points-firstpoint-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:).closure@points-firstpoint-map#closure#closure(point)#callsite#points[firstPoint...].map`
### PowerHistory.portSamples(_:).closure@points-firstpoint-map（closure）
**所属类型：** `PowerHistory.portSamples(_:)`
**完整签名：** `closure(point)`
**起止行：** 240–242
**访问级别：** private
**功能与设计目的：** 映射一个 PowerPoint 为原始样本或断点。
**输入参数：** point
**返回值与错误：** 调用 sample(at:port)，缺失时造 -1 样本。
**实现流程：** 调用 sample(at:port)，缺失时造 -1 样本。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:)#method#private func portSamples(_ port: Int) -> [CaptureSample]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 构造值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 捕获 port。
**算法及性能：** 捕获 port。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.portSamples(_:)#method#private func portSamples(_ port: Int) -> [CaptureSample]`
**语法位置：** `points-firstpoint-map`
**触发条件：** 父实现体执行对应 map/contains/first(where:) 调用时。
**捕获值：** PowerPoint 当前点。
**闭包输入输出：** point → Void (implicit)。
**闭包状态变化：** 无外部状态变化。

<a id="sym-powerhistory-powerhistory-demo-c3only-samples-now-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.demo(c3Only:samples:now:)#method#public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory`
### PowerHistory.demo(c3Only:samples:now:)（method）
**所属类型：** `PowerHistory`
**完整签名：** `public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory`
**起止行：** 247–278
**访问级别：** public
**功能与设计目的：** 创建确定性演示曲线。
**输入参数：** c3Only: Bool = false, samples: Int = 180, now: Double? = nil
**返回值与错误：** 固定 seed，n 至少 2；生成 n+1 个从 base 向前排列点；依 c3Only 生成正弦/扰动功率并更新 lastT/revision。
**实现流程：** 固定 seed，n 至少 2；生成 n+1 个从 base 向前排列点；依 c3Only 生成正弦/扰动功率并更新 lastT/revision。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改局部 seed、分配 points。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 演示数据，不是测量值；瓦数至 0.1。
**算法及性能：** 演示数据，不是测量值；瓦数至 0.1。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift::PowerHistoryTests::testDemo::func testDemo()`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerhistory-demo-c3only-samples-now-unit-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.demo(c3Only:samples:now:).unit()#nested_function#func unit() -> Double`
### PowerHistory.demo(c3Only:samples:now:).unit()（nested_function）
**所属类型：** `PowerHistory.demo(c3Only:samples:now:)`
**完整签名：** `func unit() -> Double`
**起止行：** 252–257
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 推进 xorshift64 并产出千分位扰动。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** 按 13/7/17 位移 XOR；取 seed%1000 再除 1000。
**实现流程：** 按 13/7/17 位移 XOR；取 seed%1000 再除 1000。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.demo(c3Only:samples:now:)#method#public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 捕获并更新 seed。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** O(1)，每次可复现。
**算法及性能：** O(1)，每次可复现。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerHistory.demo(c3Only:samples:now:)#method#public static func demo(c3Only: Bool = false, samples: Int = 180, now: Double? = nil) -> PowerHistory`
**语法位置：** `unit()`
**触发条件：** 父函数生成每个演示点时。
**捕获值：** 可变 seed。
**闭包输入输出：** 无参数 → Double。
**闭包状态变化：** 更新 seed。

<a id="sym-powerhistory-powerchartprojectioncache-init-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerChartProjectionCache.init()#initializer#public init()`
### PowerChartProjectionCache.init()（initializer）
**所属类型：** `PowerChartProjectionCache`
**完整签名：** `public init()`
**起止行：** 293–293
**访问级别：** public
**功能与设计目的：** 创建空缓存。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** entry 默认 nil。
**实现流程：** entry 默认 nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 初始化值。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 无。
**算法及性能：** 无。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerchartprojectioncache-projection-for-deviceid-seconds-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerChartProjectionCache.projection(for:deviceID:seconds:at:)#method#public mutating func projection(for history: PowerHistory, deviceID: String?, seconds: Int, at now: Double = PowerHistory.now) -> PowerChartProjection`
### PowerChartProjectionCache.projection(for:deviceID:seconds:at:)（method）
**所属类型：** `PowerChartProjectionCache`
**完整签名：** `public mutating func projection(for history: PowerHistory, deviceID: String?, seconds: Int, at now: Double = PowerHistory.now) -> PowerChartProjection`
**起止行：** 295–304
**访问级别：** public
**功能与设计目的：** 按 Key 重用或重算投影。
**输入参数：** for history: PowerHistory, deviceID: String?, seconds: Int, at now: Double = PowerHistory.now
**返回值与错误：** key 含设备、内容版本、历史数、末时间、窗口秒与 Int(now)；命中直接返回；否则 chartProjection 后保存。
**实现流程：** key 含设备、内容版本、历史数、末时间、窗口秒与 Int(now)；命中直接返回；否则 chartProjection 后保存。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** mutating 写 entry。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 只缓存一个结果；now 同一整秒内变化不更新。
**算法及性能：** 只缓存一个结果；now 同一整秒内变化不更新。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。

<a id="sym-powerhistory-powerchartprojectioncache-clear-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/PowerHistory.swift#PowerChartProjectionCache.clear()#method#public mutating func clear()`
### PowerChartProjectionCache.clear()（method）
**所属类型：** `PowerChartProjectionCache`
**完整签名：** `public mutating func clear()`
**起止行：** 306–306
**访问级别：** public
**功能与设计目的：** 清空缓存。
**输入参数：** 无显式参数；读取 self 的历史/缓存状态
**返回值与错误：** entry=nil。
**实现流程：** entry=nil。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** mutating 清理。
**并发及生命周期：** 同步 Sendable 值计算；mutating 方法仅修改调用方持有的值。
**边界条件：** 下次重算。
**算法及性能：** 下次重算。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有直接覆盖此实现体的 XCTest；本轮未运行 XCTest，执行状态未验证。
