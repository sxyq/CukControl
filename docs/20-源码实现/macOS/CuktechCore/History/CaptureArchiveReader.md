# CaptureArchiveReader.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`
源码路径：`src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift`  
需求 R-11。PanelModel.loadCaptures 调用读取入口。测试目录当前未发现归档读取用例；未执行。

## 类型与属性

`CaptureArchiveReader` 为无状态 enum；无存储属性。

## 实现体

<a id="sym-capturearchivereader-capturearchivereader-read-in-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
### CaptureArchiveReader.read(in:)（method）
**完整签名：** `public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
**所属类型：** `CaptureArchiveReader`
**起止行：** 4–44
**访问级别：** public
**功能与设计目的：** 读取 JSON 与 gzip 批量采集记录，按 id 去重并报告不可读文件数。
**输入参数：** directory：归档目录 URL。；CSV 参数：in directory: URL) throws -> (records: [CaptureResult], unreadable: Int
**返回值与错误：** records 按 startedAt 降序；unreadable 为逐文件失败数；目录枚举错误整体抛出。；CSV 返回语义：(records: [CaptureResult], unreadable: Int)
**实现流程：** 列目录；筛 JSON/JSON.GZ 并排序；逐文件读取或运行 gzip；先尝试四记录批量解码并验证端口/时间/设备一致，再退到单条解码；校验端口和起止时间；按 id 汇总；捕获单文件错误并累加 unreadable；最终排序。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures()#method#func loadCaptures()；src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#PanelModel.loadCaptures().closure@capturesqueue-async#closure#closure()#callsite#capturesQueue.async；被调者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@batch-allsatisfy#closure#closure($0)#callsite#batch.allSatisfy(；src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@filter#closure#closure($0)#callsite#.filter；src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@guard-records-allsatisfy#closure#closure($0)#callsite#guard records.allSatisfy(；src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@return-results-values-sorted#closure#closure($0, $1)#callsite#return (results.values.sorted；src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@sorted#closure#closure($0, $1)#callsite#.sorted
**状态与副作用：** 读取目录/文件；gzip 分支启动 /usr/bin/gzip 并读取 stdout；不改归档。
**并发及生命周期：** 同步阻塞函数，无 Actor；gzip 子进程由当前线程等待。
**边界条件：** 无效单文件计 unreadable 后继续；目录读取失败向上传播。
**算法及性能：** 筛选 O(n)、排序 O(n log n)；暂存解压数据与记录，内存随数据量增长。
**需求及验证证据：** 需求编号：R-11；`src/macos/Tests/` 中未发现 `CaptureArchiveReader.read(in:)` 的直接用例；本轮未运行 XCTest，说明依据当前源码。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-filter-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@filter#closure#closure($0)#callsite#.filter`
### CaptureArchiveReader.read(in:).closure@filter（closure）
**完整签名：** `closure($0)`
**所属类型：** `CaptureArchiveReader.read(in:)`
**起止行：** 6–6
**访问级别：** public
**功能与设计目的：** 筛选 .json 与 .json.gz 文件。
**输入参数：** 一个 URL。；CSV 参数：$0
**返回值与错误：** 匹配扩展或双后缀时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 比较 pathExtension 与 lastPathComponent 后缀。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只参与筛选。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 扩展名比较区分大小写。
**算法及性能：** 每项 O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
**语法位置：** directory files.filter(json-or-json.gz)#1
**触发条件：** contentsOfDirectory 返回条目后。
**捕获值：** 无。
**闭包输入输出：** URL -> Bool。
**闭包状态变化：** 无。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-sorted-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@sorted#closure#closure($0, $1)#callsite#.sorted`
### CaptureArchiveReader.read(in:).closure@sorted（closure）
**完整签名：** `closure($0, $1)`
**所属类型：** `CaptureArchiveReader.read(in:)`
**起止行：** 7–7
**访问级别：** public
**功能与设计目的：** 让 gzip 项排在普通 JSON 前。
**输入参数：** 两个 URL。；CSV 参数：$0, $1
**返回值与错误：** 左为 gz、右非 gz 时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 比较双方 pathExtension。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 定义排序，不改文件。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 同类文件无次级排序。
**算法及性能：** 比较 O(1)，整体排序 O(n log n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
**语法位置：** files.sorted(gzip-first)#1
**触发条件：** 筛选后排序。
**捕获值：** 无。
**闭包输入输出：** (URL,URL) -> Bool。
**闭包状态变化：** 无。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-batch-allsatisfy-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@batch-allsatisfy#closure#closure($0)#callsite#batch.allSatisfy(`
### CaptureArchiveReader.read(in:).closure@batch-allsatisfy（closure）
**完整签名：** `closure($0)`
**所属类型：** `CaptureArchiveReader.read(in:)`
**起止行：** 27–28
**访问级别：** public
**功能与设计目的：** 验证批量结果来自同一采集和设备。
**输入参数：** 一条 CaptureResult；捕获 first。；CSV 参数：$0
**返回值与错误：** startedAt、endedAt、deviceAddress 全匹配时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 比较三字段。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只校验，不改记录。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 此前要求 batch.count=4 且端口为 1…4。
**算法及性能：** 每条 O(1)，最多四条。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
**语法位置：** batch.allSatisfy(same start/end/device)#1
**触发条件：** 数组解码并通过数量/端口初筛后。
**捕获值：** first。
**闭包输入输出：** CaptureResult -> Bool。
**闭包状态变化：** 无。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-guard-records-allsatisfy-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@guard-records-allsatisfy#closure#closure($0)#callsite#guard records.allSatisfy(`
### CaptureArchiveReader.read(in:).closure@guard-records-allsatisfy（closure）
**完整签名：** `closure($0)`
**所属类型：** `CaptureArchiveReader.read(in:)`
**起止行：** 35–35
**访问级别：** public
**功能与设计目的：** 验证端口范围和采集时间次序。
**输入参数：** 一条 CaptureResult。；CSV 参数：$0
**返回值与错误：** portIndex 在 1…4 且 startedAt<=endedAt 时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 检查 ClosedRange.contains 与日期次序。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只校验。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 空数组通过 allSatisfy。
**算法及性能：** O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
**语法位置：** records.allSatisfy(valid port/date)#1
**触发条件：** 单条或批次解码后。
**捕获值：** 无。
**闭包输入输出：** CaptureResult -> Bool。
**闭包状态变化：** 无。

<a id="sym-capturearchivereader-capturearchivereader-read-in-closure-return-results-values-sorted-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:).closure@return-results-values-sorted#closure#closure($0, $1)#callsite#return (results.values.sorted`
### CaptureArchiveReader.read(in:).closure@return-results-values-sorted（closure）
**完整签名：** `closure($0, $1)`
**所属类型：** `CaptureArchiveReader.read(in:)`
**起止行：** 43–43
**访问级别：** public
**功能与设计目的：** 按采集开始时间由新到旧排序。
**输入参数：** 两个 CaptureResult。；CSV 参数：$0, $1
**返回值与错误：** 左侧较新时 true。；CSV 返回语义：Void (implicit)
**实现流程：** 比较 startedAt。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 建立返回数组。
**并发及生命周期：** 同步、不逃逸。
**边界条件：** 相同开始时间无次级排序。
**算法及性能：** O(n log n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/History/CaptureArchiveReader.swift#CaptureArchiveReader.read(in:)#method#public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int)`
**语法位置：** results.values.sorted(start descending)#1
**触发条件：** 全部归档项处理结束。
**捕获值：** 无。
**闭包输入输出：** (CaptureResult,CaptureResult) -> Bool。
**闭包状态变化：** 不改 results 字典。



