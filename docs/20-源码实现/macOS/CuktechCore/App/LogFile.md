# LogFile.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/App/LogFile.swift`

## 类型与属性

LogFile 是 @unchecked Sendable 引用类型；实例持有不可变 url。嵌套 RetryState 保存 failures 与 nextAttempt。静态状态包括串行 utility 队列、ISO8601DateFormatter、1,048,576-byte 上限、retryStates 与 reportedCapacityPaths。

## 实现体

<a id="sym-logfile-logfile-init-url-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.init(url:)#initializer#public init(url: URL)`
### LogFile.init(url:)（initializer）
**所属类型：** `LogFile`
**完整签名：** `public init(url: URL)`
**起止行：** 16–18
**访问级别：** public
**功能与设计目的：** 保存日志目标 URL。
**输入参数：** url: URL
**返回值与错误：** 赋值给不可变实例属性。
**实现流程：** 赋值给不可变实例属性。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 只初始化路径。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 不检查目录或文件；O(1)。
**算法及性能：** 不检查目录或文件；O(1)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-write-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:)#method#public func write(_ line: String)`
### LogFile.write(_:)（method）
**所属类型：** `LogFile`
**完整签名：** `public func write(_ line: String)`
**起止行：** 20–23
**访问级别：** public
**功能与设计目的：** 异步加入一行带 ISO-8601 时间戳的日志。
**输入参数：** _ line: String
**返回值与错误：** 捕获调用时 Date；排入单例串行 utility 队列；格式化并调用 append。
**实现流程：** 捕获调用时 Date；排入单例串行 utility 队列；格式化并调用 append。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.writeWithinLimit(_:)#method#private func writeWithinLimit(_ data: Data)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.append(_:)#method#private func append(_ data: Data)；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:).closure@self-queue-async#closure#closure()#callsite#Self.queue.async
**状态与副作用：** 写文件的工作异步执行。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 调用立即返回；队列顺序串行。
**算法及性能：** 调用立即返回；队列顺序串行。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-write-closure-self-queue-async-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:).closure@self-queue-async#closure#closure()#callsite#Self.queue.async`
### LogFile.write(_:).closure@self-queue-async（closure）
**所属类型：** `LogFile.write(_:)`
**完整签名：** `closure()`
**起止行：** 22–22
**访问级别：** public
**功能与设计目的：** 在串行队列格式化并追加单行。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** 构造 [timestamp] line 加 LF 的 UTF-8 Data，调用 append。
**实现流程：** 构造 [timestamp] line 加 LF 的 UTF-8 Data，调用 append。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:)#method#public func write(_ line: String)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** DispatchQueue.async 将 block 排入 LogFile 的串行 utility 队列，稍后调用。
**状态与副作用：** 访问 self 与静态 formatter；触发文件写入。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 触发依赖 GCD 队列调度。
**算法及性能：** 触发依赖 GCD 队列调度。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:)#method#public func write(_ line: String)`
**语法位置：** `self-queue-async`
**触发条件：** 父实现体检查 24 位 hex 字符串时。
**捕获值：** 由父闭包调用提供的当前元素；无可变捕获。
**闭包输入输出：**  → Bool。
**闭包状态变化：** 无。

<a id="sym-logfile-logfile-flush-closure-public-func-flush-self-queue-sync-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.flush().closure@public-func-flush-self-queue-sync#closure#closure()#callsite#public func flush() { Self.queue.sync`
### LogFile.flush().closure@public-func-flush-self-queue-sync（closure）
**所属类型：** `LogFile.flush()`
**完整签名：** `closure()`
**起止行：** 25–25
**访问级别：** public
**功能与设计目的：** 作为 flush 的同步队列屏障。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** 执行空闭包，等待此前串行队列任务结束。
**实现流程：** 执行空闭包，等待此前串行队列任务结束。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.flush()#method#public func flush()；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** DispatchQueue.sync 在 flush 调用期间同步执行该空闭包。
**状态与副作用：** 无额外 I/O。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 等待期间阻塞调用线程；不保证物理介质同步。
**算法及性能：** 等待期间阻塞调用线程；不保证物理介质同步。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.flush()#method#public func flush()`
**语法位置：** Self.queue.sync { }
**触发条件：** LogFile.flush() 同步等待队列后执行该空闭包。
**捕获值：** 无。
**闭包输入输出：** 无参数 → Void。
**闭包状态变化：** 无；仅作为同步队列屏障。

<a id="sym-logfile-logfile-flush-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.flush()#method#public func flush()`
### LogFile.flush()（method）
**所属类型：** `LogFile`
**完整签名：** `public func flush()`
**起止行：** 25–25
**访问级别：** public
**功能与设计目的：** 等待此前所有队列任务执行结束。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** 调用串行队列 sync 执行空闭包。
**实现流程：** 调用串行队列 sync 执行空闭包。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 阻塞调用线程。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 只等待队列，不执行 fsync；同步调用。
**算法及性能：** 只等待队列，不执行 fsync；同步调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-append-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.append(_:)#method#private func append(_ data: Data)`
### LogFile.append(_:)（method）
**所属类型：** `LogFile`
**完整签名：** `private func append(_ data: Data)`
**起止行：** 27–45
**访问级别：** private
**功能与设计目的：** 执行日志轮转、压缩与写入。
**输入参数：** _ data: Data
**返回值与错误：** 若旧文件存在先压缩；读当前大小；超 1 MiB 且旧文件不存在时移动为 .1 并尝试 gzip；最后写入当前文件。
**实现流程：** 若旧文件存在先压缩；读当前大小；超 1 MiB 且旧文件不存在时移动为 .1 并尝试 gzip；最后写入当前文件。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:)#method#public func write(_ line: String)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.fileSize(_:)#method#private func fileSize(_ file: URL) -> Int?；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.writeWithinLimit(_:)#method#private func writeWithinLimit(_ data: Data)
**状态与副作用：** 文件移动/压缩/删除/写入与容量提示。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 压缩失败时仍尝试限额写入；串行队列内调用。
**算法及性能：** 压缩失败时仍尝试限额写入；串行队列内调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有可确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-writewithinlimit-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.writeWithinLimit(_:)#method#private func writeWithinLimit(_ data: Data)`
### LogFile.writeWithinLimit(_:)（method）
**所属类型：** `LogFile`
**完整签名：** `private func writeWithinLimit(_ data: Data)`
**起止行：** 47–65
**访问级别：** private
**功能与设计目的：** 检查当前日志容量后追加或原子创建。
**输入参数：** _ data: Data
**返回值与错误：** 文件大小不可读或追加将超 1 MiB 时拒写并按路径只提示一次；现存文件 seek end/write/close；否则建目录并原子写。
**实现流程：** 文件大小不可读或追加将超 1 MiB 时拒写并按路径只提示一次；现存文件 seek end/write/close；否则建目录并原子写。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.append(_:)#method#private func append(_ data: Data)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.fileSize(_:)#method#private func fileSize(_ file: URL) -> Int?；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.write(_:)#method#public func write(_ line: String)
**状态与副作用：** 文件 I/O，容量首次溢出时向 stderr 输出提示。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 读写错误以 try? 或 guard 忽略；文件大小超限不写入。
**算法及性能：** 读写错误以 try? 或 guard 忽略；文件大小超限不写入。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-filesize-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.fileSize(_:)#method#private func fileSize(_ file: URL) -> Int?`
### LogFile.fileSize(_:)（method）
**所属类型：** `LogFile`
**完整签名：** `private func fileSize(_ file: URL) -> Int?`
**起止行：** 67–72
**访问级别：** private
**功能与设计目的：** 读取文件属性大小。
**输入参数：** _ file: URL
**返回值与错误：** 文件不存在返回 0；否则读取 attributes.size 并转 Int。
**实现流程：** 文件不存在返回 0；否则读取 attributes.size 并转 Int。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.append(_:)#method#private func append(_ data: Data)；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.writeWithinLimit(_:)#method#private func writeWithinLimit(_ data: Data)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 文件属性读取。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 属性读取或 NSNumber 缺失返回 nil。
**算法及性能：** 属性读取或 NSNumber 缺失返回 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-compress-to-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool`
### LogFile.compress(_:to:)（method）
**所属类型：** `LogFile`
**完整签名：** `private func compress(_ source: URL, to archive: URL) -> Bool`
**起止行：** 74–134
**访问级别：** private
**功能与设计目的：** 通过 /usr/bin/gzip 压缩旧日志并轮换归档。
**输入参数：** _ source: URL, to archive: URL
**返回值与错误：** 按 path 重试时间节流；建唯一临时文件；运行 gzip -c；等待至多 2 秒；超时终止并异步清理；成功则替换/移动 archive、删除 source 并清重试/容量状态。
**实现流程：** 按 path 重试时间节流；建唯一临时文件；运行 gzip -c；等待至多 2 秒；超时终止并异步清理；成功则替换/移动 archive、删除 source 并清重试/容量状态。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.append(_:)#method#private func append(_ data: Data)；被调者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:).closure@dispatchqueue-global-qos-utility-async#closure#closure()#callsite#DispatchQueue.global(qos: .utility).async；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:).closure@process-terminationhandler#closure#closure()#callsite#process.terminationHandler =；src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.recordCompressionFailure(for:at:)#method#private func recordCompressionFailure(for key: String, at now: Date)
**状态与副作用：** 启动子进程，读写/替换/删除文件及修改静态重试状态。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 启动/压缩/文件错误返回 false；超时后台继续 wait/cleanup；stderr 丢弃。
**算法及性能：** 启动/压缩/文件错误返回 false；超时后台继续 wait/cleanup；stderr 丢弃。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-logfile-logfile-compress-to-closure-process-terminationhandler-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:).closure@process-terminationhandler#closure#closure()#callsite#process.terminationHandler =`
### LogFile.compress(_:to:).closure@process-terminationhandler（closure）
**所属类型：** `LogFile.compress(_:to:)`
**完整签名：** `closure()`
**起止行：** 92–92
**访问级别：** private
**功能与设计目的：** 在 gzip 子进程终止时发出等待信号。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** terminationHandler 调 finished.signal。
**实现流程：** terminationHandler 调 finished.signal。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** Foundation Process 在 gzip 子进程终止时调用 terminationHandler。
**状态与副作用：** 唤醒同步等待的 compress。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 由 Process 框架异步回调；不检查 exit 状态。
**算法及性能：** 由 Process 框架异步回调；不检查 exit 状态。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool`
**语法位置：** `process-terminationhandler`
**触发条件：** 父实现体检查 24 位 hex 字符串时。
**捕获值：** 由父闭包调用提供的当前元素；无可变捕获。
**闭包输入输出：**  → Bool。
**闭包状态变化：** 无。

<a id="sym-logfile-logfile-compress-to-closure-dispatchqueue-global-qos-utility-async-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:).closure@dispatchqueue-global-qos-utility-async#closure#closure()#callsite#DispatchQueue.global(qos: .utility).async`
### LogFile.compress(_:to:).closure@dispatchqueue-global-qos-utility-async（closure）
**所属类型：** `LogFile.compress(_:to:)`
**完整签名：** `closure()`
**起止行：** 104–108
**访问级别：** private
**功能与设计目的：** 在超时后等待 gzip 进程退出并清理临时资源。
**输入参数：** 无显式参数；读取所属值或静态状态
**返回值与错误：** utility 全局队列执行 waitUntilExit、关闭 output 并移除 temporary。
**实现流程：** utility 全局队列执行 waitUntilExit、关闭 output 并移除 temporary。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** GCD utility 全局队列异步执行超时后的进程等待与清理 block。
**状态与副作用：** 等待子进程、关闭文件句柄、删除临时文件。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 异步运行，不阻塞原串行队列后续清理。
**算法及性能：** 异步运行，不阻塞原串行队列后续清理。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool`
**语法位置：** `dispatchqueue-global-qos-utility-async`
**触发条件：** 父实现体检查 24 位 hex 字符串时。
**捕获值：** 由父闭包调用提供的当前元素；无可变捕获。
**闭包输入输出：**  → Bool。
**闭包状态变化：** 无。

<a id="sym-logfile-logfile-recordcompressionfailure-for-at-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.recordCompressionFailure(for:at:)#method#private func recordCompressionFailure(for key: String, at now: Date)`
### LogFile.recordCompressionFailure(for:at:)（method）
**所属类型：** `LogFile`
**完整签名：** `private func recordCompressionFailure(for key: String, at now: Date)`
**起止行：** 136–141
**访问级别：** private
**功能与设计目的：** 记录失败次数和下一次允许尝试时间。
**输入参数：** for key: String, at now: Date
**返回值与错误：** 读取或创建 RetryState；失败数最多 3；第 3 次后延迟 60 秒，否则 1 秒；写回静态字典。
**实现流程：** 读取或创建 RetryState；失败数最多 3；第 3 次后延迟 60 秒，否则 1 秒；写回静态字典。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/App/LogFile.swift#LogFile.compress(_:to:)#method#private func compress(_ source: URL, to archive: URL) -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改 retryStates。
**并发及生命周期：** LogFile 的写入和私有 I/O 由串行 utility 队列执行；flush 同步等待队列。
**边界条件：** 状态以规范化 source 路径为 key。
**算法及性能：** 状态以规范化 source 路径为 key。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
