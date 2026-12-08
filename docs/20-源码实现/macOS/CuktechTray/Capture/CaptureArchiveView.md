# CaptureArchiveView.swift

源码路径：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift  
模块：CuktechTray/Capture  
源码版本：5ce95d67116dd8ab943c62da124c6caaa9387a89  
实现体：12（7 个 getter、5 个闭包）  
需求：R-10 实时曲线；R-11 采集、归档与 CSV

## 类型与数据流

CaptureArchiveEntry 将一组 CaptureResult 包装为列表记录。DashboardView 通过 CaptureResult.orderedArchiveGroups 生成归档组；CaptureArchiveView 接收 PanelModel、selection 和组列表，显示实时采集、选中报告、空状态及错误。实时曲线使用 CaptureTraceView；归档报告使用 CapturePortReportView。

实时分支要求 selection == "live" 且 capturePort、captureStats 均存在。capturePort 从 1-based 转成曲线的 0-based 索引。错误文字按 archiveError ?? error 选择，归档错误优先。

| 类型/属性 | 类型及行为 |
| --- | --- |
| CaptureArchiveEntry.records | let [CaptureResult]，归档组记录 |
| CaptureArchiveEntry.record | 返回 records[0]，组内代表记录 |
| CaptureArchiveEntry.id | 返回 record.archiveGroupID，Identifiable 标识 |
| CaptureArchiveEntry.title | 按 startedAt 生成年、月、日 |
| CaptureArchiveEntry.timeRange | 同日显示结束时分秒，跨日显示完整结束日期 |
| CaptureArchiveEntry.periodText | 拼接 title 与 timeRange |
| CaptureArchiveEntry.energyText | 累计 records 中各项 stats.energyWh，格式为三位小数 |
| CaptureArchiveView.model | @ObservedObject PanelModel |
| CaptureArchiveView.selection | String?，实时、归档组 ID 或空选择 |
| CaptureArchiveView.records | [CaptureArchiveEntry] |
| CaptureArchiveView.reduceMotion | accessibilityReduceMotion 环境值 |
| CaptureArchiveView.body | 根据状态构造 SwiftUI 内容 |

## 实现体

### CaptureArchiveEntry.record
<a id="sym-capturearchiveview-capturearchiveentry-record-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.record#getter#var record: CaptureResult { get }  
签名/行号：var record: CaptureResult { get }，第 6 行。  
行为：返回 records[0]。id、title、timeRange、periodText、energyText 和视图分支读取此代表项。  
边界：records 必须非空；调用路径由非空归档分组或单记录报告组构造。空数组会触发越界。  
副作用/并发：同步只读，O(1)，无写入或异步任务。

### CaptureArchiveEntry.id
<a id="sym-capturearchiveview-capturearchiveentry-id-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.id#getter#var id: String { get }  
签名/行号：var id: String { get }，第 7 行。  
行为：返回 record.archiveGroupID，作为 Identifiable 身份和归档选择值。  
调用关系：DashboardView 列表及 CaptureArchiveView.body 按组 ID 选择。  
副作用/并发：同步纯读，O(1)；继承 record 的非空前提。

### CaptureArchiveEntry.title
<a id="sym-capturearchiveview-capturearchiveentry-title-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.title#getter#var title: String { get }  
签名/行号：var title: String { get }，第 9–11 行。  
行为：格式化 record.startedAt 的年、两位月份和两位日期。  
调用关系：periodText 使用；同步调用 Foundation 日期格式 API。无状态写入。

### CaptureArchiveEntry.timeRange
<a id="sym-capturearchiveview-capturearchiveentry-timerange-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.timeRange#getter#var timeRange: String { get }  
签名/行号：var timeRange: String { get }，第 12–16 行。  
行为：开始时间固定显示时分秒；结束时间由 Calendar.current.isDate(_:inSameDayAs:) 判定，同日仅显示时分秒，跨日增加日期。  
调用关系：periodText 使用；同步只读，日期判定采用当前系统日历。

### CaptureArchiveEntry.periodText
<a id="sym-capturearchiveview-capturearchiveentry-periodtext-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.periodText#getter#var periodText: String { get }  
签名/行号：var periodText: String { get }，第 17 行。  
行为：拼接 title 和 timeRange，供 CapturePortReportView 显示。同步字符串构造，无持久化副作用。

### CaptureArchiveEntry.energyText
<a id="sym-capturearchiveview-capturearchiveentry-energytext-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.energyText#getter#var energyText: String { get }  
签名/行号：var energyText: String { get }，第 18–20 行。  
行为：records.reduce 累加每条记录的 stats.energyWh，再用 String(format: "%.3f", ...) 格式化。空数组输出 0.000。它读取归档累计值，不重算 samples 积分。  
复杂度：r 条记录为 O(r) 时间、O(1) 额外空间；本轮没有 UI 性能量测。

### energyText 的 reduce 闭包
<a id="sym-capturearchiveview-capturearchiveentry-energytext-closure-string-format-3f-records-reduce-0-closure-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveEntry.energyText.closure@string-format-3f-records-reduce-0#closure#closure($0, $1)#callsite#String(format: "%.3f", records.reduce(0)  
签名/行号：closure($0, $1)，第 19 行。  
父实现体：CaptureArchiveEntry.energyText。  
输入输出：Double 累加器、CaptureResult → 新 Double 累加器；读取 stats.energyWh。每条记录调用一次。  
状态：同步、非逃逸的纯计算；无外部可变状态。

### CaptureArchiveView.body
<a id="sym-capturearchiveview-capturearchiveview-body-getter-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body#getter#var body: some View { get }  
签名/行号：var body: some View { get }，第 29–70 行。  
行为顺序：实时选择且端口与统计齐全时展示采集详情；否则用 records.first(where:) 查找所选归档组；无匹配项时显示“采集已结束”或“暂无采集记录”；最后追加错误文字。  
调用关系：实时分支创建 CaptureTraceView；归档分支创建 CapturePortReportView 并以 entry.id 作为视图身份；首个归档 ID 比较由闭包执行。  
副作用/并发：声明式构造 View，不写记录、不改模型、不发送设备命令，不创建 Task 或定时器。  
边界与动画：live 缺 capturePort 或 captureStats 时不进实时分支。减少动态效果开启时禁用动画，否则 selection 改变时使用 0.16 秒 ease-out。归档查找最坏 O(r)。

### body 的 Group 闭包
<a id="sym-capturearchiveview-capturearchiveview-body-closure-group-closure-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body.closure@group#closure#closure()#callsite#Group  
签名/行号：closure()，第 30–67 行。父实现体：CaptureArchiveView.body。  
行为：组合实时、归档详情、无数据三个 SwiftUI 条件分支。无输入参数、无状态写入。

### 实时分支的 ScrollView 闭包
<a id="sym-capturearchiveview-capturearchiveview-body-closure-group-closure-scrollview-closure-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body.closure@group.closure@scrollview#closure#closure()#callsite#ScrollView  
签名/行号：closure()，第 32–47 行。父实现体：Group 闭包。  
行为：创建可滚动详情，含设备标签、采集摘要、曲线、峰值功率与采样次数。只构造 View，无异步任务。

### 实时详情的 VStack 闭包
<a id="sym-capturearchiveview-capturearchiveview-body-closure-group-closure-scrollview-closure-vstack-alignment-leading-spacing-22-closure-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body.closure@group.closure@scrollview.closure@vstack-alignment-leading-spacing-22#closure#closure()#callsite#VStack(alignment: .leading, spacing: 22)  
签名/行号：closure()，第 33–45 行。父实现体：ScrollView 闭包。  
行为：按源码顺序组成状态标签、文字、曲线和 LabeledContent；固定数量的视图节点，不遍历归档组。

### 归档选择的 first(where:) 闭包
<a id="sym-capturearchiveview-capturearchiveview-body-closure-group-closure-else-if-let-entry-records-first-where-closure-sig1"></a>

Symbol_ID：src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#CaptureArchiveView.body.closure@group.closure@else-if-let-entry-records-first-where#closure#closure($0)#callsite#} else if let entry = records.first(where:  
签名/行号：closure($0)，第 48 行。父实现体：CaptureArchiveView.body。  
输入输出：CaptureArchiveEntry → Bool；比较 entry.id 与 selection。  
触发及边界：实时条件不成立后顺序扫描，返回首个匹配组；无匹配时进入空状态。最坏 O(r)。

## 测试及维护

CaptureTests.swift 覆盖采集统计和 CSV，不包含该 SwiftUI 视图的交互、动画或错误展示。当前没有直接 UI 测试。本轮没有运行 XCTest、窗口交互或视图性能量测。改动实时分支时保留端口与统计必须同时存在的条件；改动归档身份时同步核对 DashboardView 与 CapturePortReportView。

