# MibleSession.swift

source_revision: `5ce95d67116dd8ab943c62da124c6caaa9387a89`  
源码路径：`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift`

## 类型与属性

| 类型 | 属性与常量 |
| --- | --- |
| `MibleError` | `badToken`, `notAuthenticated`, `authentication`, `auth`, `timeout`, `io`, `description` |
| `NotifyQueue` | `lock`, `items`, `firstItem` |
| `AsyncCommandMutex.Waiter` | `id`, `continuation` |
| `AsyncCommandMutex` | `lock`, `locked`, `waiters` |
| `MibleSession` | 协议常量 `cmdLogin/cmdSendKey/cmdSendInfo/cmdClear/rcvRdy/rcvOk/keepAlive/hkdfInfo/maxFrames=100`；`link`, `token`, `commandMutex`, `queues`, `devKey`, `appKey`, `devIv`, `appIv`, `sendIt`, `devItHi`, `lastDevItLo`, `miotSeq`, `authenticated`, `trace`, `onPush` |

NotifyQueue 与 AsyncCommandMutex 用 NSLock 保护共享状态。MibleSession 是 `@unchecked Sendable` 引用类型而非 Actor；持有 MibleLink、12-byte token、各通道队列、app/device 密钥与 IV、加密计数器、MIoT 序号及回调。

## 实现体

<a id="sym-miblesession-mibleerror-description-getter-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleError.description#getter#public var description: String { get }`
### MibleError.description（getter）
**所属类型：** `MibleError`
**完整签名：** `public var description: String { get }`
**起止行：** 11–20
**访问级别：** public
**功能与设计目的：** 把 MibleError case 转为可读错误文本。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 按 case 返回固定文本或关联 String。
**实现流程：** 按 case 返回固定文本或关联 String。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 纯读。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 不恢复错误。
**算法及性能：** 不恢复错误。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-notifyqueue-push-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.push(_:)#method#func push(_ data: [UInt8])`
### NotifyQueue.push(_:)（method）
**所属类型：** `NotifyQueue`
**完整签名：** `func push(_ data: [UInt8])`
**起止行：** 31–33
**访问级别：** internal（未显式声明）
**功能与设计目的：** 把通知字节同步追加到队列。
**输入参数：** _ data: [UInt8]
**返回值与错误：** 锁定、append、解锁。
**实现流程：** 锁定、append、解锁。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改 items。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 线程同步由 NSLock 保证。
**算法及性能：** 线程同步由 NSLock 保证。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadPreservesQueuedNotification::func testCancelledReadPreservesQueuedNotification() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-notifyqueue-clear-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.clear()#method#func clear()`
### NotifyQueue.clear()（method）
**所属类型：** `NotifyQueue`
**完整签名：** `func clear()`
**起止行：** 35–37
**访问级别：** internal（未显式声明）
**功能与设计目的：** 原子清空通知队列。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 锁定；移除 items 并重置 firstItem；解锁。
**实现流程：** 锁定；移除 items 并重置 firstItem；解锁。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 丢弃全部待取通知。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 同步方法。
**算法及性能：** 同步方法。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-notifyqueue-pop-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.pop()#method#private func pop() -> [UInt8]?`
### NotifyQueue.pop()（method）
**所属类型：** `NotifyQueue`
**完整签名：** `private func pop() -> [UInt8]?`
**起止行：** 39–52
**访问级别：** private
**功能与设计目的：** 在锁内取队首通知并按需压缩数组前缀。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** defer 解锁；无数据 nil；取 items[firstItem] 并递增；耗尽时清数组；前缀≥64且占至少一半时 removeFirst。
**实现流程：** defer 解锁；无数据 nil；取 items[firstItem] 并递增；耗尽时清数组；前缀≥64且占至少一半时 removeFirst。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.read(timeout:)#method#func read(timeout: TimeInterval) async throws -> [UInt8]?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改队列数组和游标。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** FIFO；锁覆盖全部修改。
**算法及性能：** FIFO；锁覆盖全部修改。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-notifyqueue-pop-defer-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.pop().$defer#nested_function#lock.lock(); defer`
### NotifyQueue.pop().$defer（nested_function）
**所属类型：** `NotifyQueue.pop()`
**完整签名：** `lock.lock(); defer`
**起止行：** 40–40
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 保证 pop 任意返回路径均释放 NSLock。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 函数退出时执行 lock.unlock。
**实现流程：** 函数退出时执行 lock.unlock。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.pop()#method#private func pop() -> [UInt8]?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 释放锁。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** Swift defer 的局部清理。
**算法及性能：** Swift defer 的局部清理。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.pop()#method#private func pop() -> [UInt8]?`
**语法位置：** `$defer`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** 父实现体中的 self、通道状态或局部变量。
**闭包输入输出：** 源码闭包参数 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-notifyqueue-read-timeout-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.read(timeout:)#method#func read(timeout: TimeInterval) async throws -> [UInt8]?`
### NotifyQueue.read(timeout:)（method）
**所属类型：** `NotifyQueue`
**完整签名：** `func read(timeout: TimeInterval) async throws -> [UInt8]?`
**起止行：** 54–62
**访问级别：** internal（未显式声明）
**功能与设计目的：** 异步轮询通知直到可取、超时或取消。
**输入参数：** timeout: TimeInterval
**返回值与错误：** 用 systemUptime 建 deadline；循环 checkCancellation、pop；超时 nil；否则 sleep 10ms。
**实现流程：** 用 systemUptime 建 deadline；循环 checkCancellation、pop；超时 nil；否则 sleep 10ms。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#NotifyQueue.pop()#method#private func pop() -> [UInt8]?
**状态与副作用：** 任务挂起/恢复。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 精度约 10ms；取消抛 CancellationError。
**算法及性能：** 精度约 10ms；取消抛 CancellationError。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadPreservesQueuedNotification::func testCancelledReadPreservesQueuedNotification() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-asynccommandmutex-acquire-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire()#method#func acquire() async throws`
### AsyncCommandMutex.acquire()（method）
**所属类型：** `AsyncCommandMutex`
**完整签名：** `func acquire() async throws`
**起止行：** 77–97
**访问级别：** internal（未显式声明）
**功能与设计目的：** 获取轻量异步互斥许可，等待可取消。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 创建 UUID；CancellationHandler 内用 continuation；锁保护检查取消、立即占锁或 FIFO 入列；取消处理器移除对应 waiter。
**实现流程：** 创建 UUID；CancellationHandler 内用 continuation；锁保护检查取消、立即占锁或 FIFO 入列；取消处理器移除对应 waiter。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@oncancel#closure#closure()#callsite#} onCancel:；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.cancel(_:)#method#private func cancel(_ id: UUID)
**状态与副作用：** 可能设置 locked 或追加 waiter。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 抛 CancellationError；NSLock 只保护同步状态。
**算法及性能：** 抛 CancellationError；NSLock 只保护同步状态。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testAsyncCommandMutexSerializesConcurrentCallers::func testAsyncCommandMutexSerializesConcurrentCallers() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledMutexWaiterDoesNotBlockFollowingWaiter::func testCancelledMutexWaiterDoesNotBlockFollowingWaiter() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler`
### AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler（closure）
**所属类型：** `AsyncCommandMutex.acquire()`
**完整签名：** `closure()`
**起止行：** 79–94
**访问级别：** internal（未显式声明）
**功能与设计目的：** 作为 cancellation handler 的操作体执行 continuation 注册。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 调用 withCheckedThrowingContinuation。
**实现流程：** 调用 withCheckedThrowingContinuation。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire()#method#func acquire() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation#closure#closure(cont)#callsite#try await withCheckedThrowingContinuation
**框架动态调用：** Swift Concurrency 的 withTaskCancellationHandler 在 handler 作用域中执行 operation 闭包。
**状态与副作用：** 捕获 self 与 waiter id。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 由 Swift Concurrency 在 acquire 中调用。
**算法及性能：** 由 Swift Concurrency 在 acquire 中调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire()#method#func acquire() async throws`
**语法位置：** `try-await-withtaskcancellationhandler`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** 父实现体中的 self、通道状态或局部变量。
**闭包输入输出：** 源码闭包参数 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation#closure#closure(cont)#callsite#try await withCheckedThrowingContinuation`
### AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation（closure）
**所属类型：** `AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler`
**完整签名：** `closure(cont)`
**起止行：** 80–93
**访问级别：** internal（未显式声明）
**功能与设计目的：** 在锁内立即授予锁或登记 continuation。
**输入参数：** cont
**返回值与错误：** 已取消则解锁并抛取消；未锁则设 locked 并 resume；否则追加 Waiter 后解锁。
**实现流程：** 已取消则解锁并抛取消；未锁则设 locked 并 resume；否则追加 Waiter 后解锁。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** withCheckedThrowingContinuation 同步执行 continuation body 并提供 continuation。
**状态与副作用：** 修改 locked/waiters 并恢复 continuation。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 每个 continuation 只由 acquire/release/cancel 中一个路径恢复。
**算法及性能：** 每个 continuation 只由 acquire/release/cancel 中一个路径恢复。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler#closure#closure()#callsite#try await withTaskCancellationHandler`
**语法位置：** `try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** self、waiter UUID 与 continuation。
**闭包输入输出：** cont → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-asynccommandmutex-acquire-closure-oncancel-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire().closure@oncancel#closure#closure()#callsite#} onCancel:`
### AsyncCommandMutex.acquire().closure@oncancel（closure）
**所属类型：** `AsyncCommandMutex.acquire()`
**完整签名：** `closure()`
**起止行：** 94–96
**访问级别：** internal（未显式声明）
**功能与设计目的：** 把任务取消映射到 waiter 移除。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 调用 self.cancel(id)。
**实现流程：** 调用 self.cancel(id)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire()#method#func acquire() async throws；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**框架动态调用：** Swift Concurrency 在关联任务取消时调用 onCancel。
**状态与副作用：** 可能移除队列 waiter 并恢复取消。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 运行时取消回调；不等待锁。
**算法及性能：** 运行时取消回调；不等待锁。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire()#method#func acquire() async throws`
**语法位置：** `oncancel`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** self 与 waiter UUID。
**闭包输入输出：** 源码闭包参数 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-asynccommandmutex-cancel-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.cancel(_:)#method#private func cancel(_ id: UUID)`
### AsyncCommandMutex.cancel(_:)（method）
**所属类型：** `AsyncCommandMutex`
**完整签名：** `private func cancel(_ id: UUID)`
**起止行：** 99–105
**访问级别：** private
**功能与设计目的：** 移除指定等待者并以取消恢复。
**输入参数：** _ id: UUID
**返回值与错误：** 锁定；firstIndex 找 UUID；不存在则解锁返回；移除 waiter、解锁、resume throwing。
**实现流程：** 锁定；firstIndex 找 UUID；不存在则解锁返回；移除 waiter、解锁、resume throwing。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.acquire()#method#func acquire() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.cancel(_:).closure@guard-let-index-waiters-firstindex-where#closure#closure($0)#callsite#guard let index = waiters.firstIndex(where:
**状态与副作用：** 修改 waiters。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 已获得锁的任务不在等待数组，不会被本方法释放。
**算法及性能：** 已获得锁的任务不在等待数组，不会被本方法释放。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledMutexWaiterDoesNotBlockFollowingWaiter::func testCancelledMutexWaiterDoesNotBlockFollowingWaiter() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadPreservesQueuedNotification::func testCancelledReadPreservesQueuedNotification() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadReleasesCommandMutex::func testCancelledReadReleasesCommandMutex() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-asynccommandmutex-cancel-closure-guard-let-index-waiters-firstindex-where-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.cancel(_:).closure@guard-let-index-waiters-firstindex-where#closure#closure($0)#callsite#guard let index = waiters.firstIndex(where:`
### AsyncCommandMutex.cancel(_:).closure@guard-let-index-waiters-firstindex-where（closure）
**所属类型：** `AsyncCommandMutex.cancel(_:)`
**完整签名：** `closure($0)`
**起止行：** 101–101
**访问级别：** private
**功能与设计目的：** 按 UUID 定位等待者位置。
**输入参数：** $0
**返回值与错误：** 比较 waiter.id 与捕获 id。
**实现流程：** 比较 waiter.id 与捕获 id。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.cancel(_:)#method#private func cancel(_ id: UUID)；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** firstIndex 首个命中，通常 UUID 唯一。
**算法及性能：** firstIndex 首个命中，通常 UUID 唯一。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.cancel(_:)#method#private func cancel(_ id: UUID)`
**语法位置：** `guard-let-index-waiters-firstindex-where`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** 目标 waiter UUID id。
**闭包输入输出：** $0 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-asynccommandmutex-release-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#AsyncCommandMutex.release()#method#func release()`
### AsyncCommandMutex.release()（method）
**所属类型：** `AsyncCommandMutex`
**完整签名：** `func release()`
**起止行：** 107–117
**访问级别：** internal（未显式声明）
**功能与设计目的：** 释放当前许可或交给队首 waiter。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 锁定；队列空则 locked=false 并解锁；否则移除首项、解锁后 resume。
**实现流程：** 锁定；队列空则 locked=false 并解锁；否则移除首项、解锁后 resume。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 修改 locked/waiters 并恢复下个 continuation。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** FIFO 移交期间 locked 保持 true。
**算法及性能：** FIFO 移交期间 locked 保持 true。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testAsyncCommandMutexSerializesConcurrentCallers::func testAsyncCommandMutexSerializesConcurrentCallers() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledMutexWaiterDoesNotBlockFollowingWaiter::func testCancelledMutexWaiterDoesNotBlockFollowingWaiter() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-init-link-token-initializer-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.init(link:token:)#initializer#public init(link: MibleLink, token: [UInt8]) throws`
### MibleSession.init(link:token:)（initializer）
**所属类型：** `MibleSession`
**完整签名：** `public init(link: MibleLink, token: [UInt8]) throws`
**起止行：** 155–160
**访问级别：** public
**功能与设计目的：** 建立传输会话并为每个 BLE 通道建通知队列。
**输入参数：** link: MibleLink, token: [UInt8]
**返回值与错误：** 要求 token 恰为 12 bytes；保存 link/token；遍历 MibleChannel.allCases 建 NotifyQueue。
**实现流程：** 要求 token 恰为 12 bytes；保存 link/token；遍历 MibleChannel.allCases 建 NotifyQueue。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 创建队列字典。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** token 长度不符抛 badToken。
**算法及性能：** token 长度不符抛 badToken。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-handlenotification-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.handleNotification(_:_:)#method#public func handleNotification(_ channel: MibleChannel, _ data: [UInt8])`
### MibleSession.handleNotification(_:_:)（method）
**所属类型：** `MibleSession`
**完整签名：** `public func handleNotification(_ channel: MibleChannel, _ data: [UInt8])`
**起止行：** 163–165
**访问级别：** public
**功能与设计目的：** 把 BLE 通知转交给对应通道队列。
**输入参数：** _ channel: MibleChannel, _ data: [UInt8]
**返回值与错误：** queues[channel]?.push(data)。
**实现流程：** queues[channel]?.push(data)。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 追加通知。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 同步入口；未知 channel 无队列时不处理。
**算法及性能：** 同步入口；未知 channel 无队列时不处理。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testBadTagDoesNotAdvanceDeviceCounter::func testBadTagDoesNotAdvanceDeviceCounter() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-authenticate-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws`
### MibleSession.authenticate()（method）
**所属类型：** `MibleSession`
**完整签名：** `public func authenticate() async throws`
**起止行：** 169–324
**访问级别：** public
**功能与设计目的：** 执行 Mible 初始化、密钥交换、登录与命令通道建立。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 清认证标志、建计时闭包；按序订阅四通道；A4 初始化并协商；处理重复 init 帧；回 F2 占位；订阅 authCtrl；执行 CMD_LOGIN/随机数/HKDF/HMAC 校验；可选挑战应答；读取认证结果；成功时 setupCommandChannel 并置 authenticated。
**实现流程：** 清认证标志、建计时闭包；按序订阅四通道；A4 初始化并协商；处理重复 init 帧；回 F2 占位；订阅 authCtrl；执行 CMD_LOGIN/随机数/HKDF/HMAC 校验；可选挑战应答；读取认证结果；成功时 setupCommandChannel 并置 authenticated。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)#method#public static func hkdfSHA256( ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int ) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#MibleCrypto.hmacSHA256(key:message:)#method#public static func hmacSHA256(key: [UInt8], message: [UInt8]) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.constantTimeEquals(_:_:)#method#private func constantTimeEquals(_ a: [UInt8], _ b: [UInt8]) -> Bool；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.randomBytes(_:)#method#private func randomBytes(_ n: Int) -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.recvAuthResponse()#method#private func recvAuthResponse() async throws -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.setupCommandChannel()#method#private func setupCommandChannel() async throws
**状态与副作用：** GATT 订阅/写入/读队列、随机数、key/IV/counter 状态、trace 回调。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 多个阶段超时抛 authentication；token 错误在 init 之前已拒；设备状态及通知顺序决定是否成功。
**算法及性能：** 多个阶段超时抛 authentication；token 错误在 init 之前已拒；设备状态及通知顺序决定是否成功。
**需求及验证证据：** 需求编号：R-03；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testBadTagDoesNotAdvanceDeviceCounter::func testBadTagDoesNotAdvanceDeviceCounter() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadReleasesCommandMutex::func testCancelledReadReleasesCommandMutex() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testEmptyPortSwitchPushIsDeliveredWhileReading::func testEmptyPortSwitchPushIsDeliveredWhileReading() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testFullAuthAndGet::func testFullAuthAndGet() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testIgnoresWrongSequenceAndResponseType::func testIgnoresWrongSequenceAndResponseType() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testLateResponseDoesNotSatisfyTheNextCommand::func testLateResponseDoesNotSatisfyTheNextCommand() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testMultiFrameReadRespectsCommandDeadline::func testMultiFrameReadRespectsCommandDeadline() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testPortPushIsParsedAndDeliveredWhileReading::func testPortPushIsParsedAndDeliveredWhileReading() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testSetAckReturnsImmediatelyWithoutOneSecondWait::func testSetAckReturnsImmediatelyWithoutOneSecondWait() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testSetDoesNotAcceptGetResultAsAcknowledgement::func testSetDoesNotAcceptGetResultAsAcknowledgement() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testSetResultIsNotDeliveredAsPushOrGetError::func testSetResultIsNotDeliveredAsPushOrGetError() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testWrongTokenFailsAtDeviceHmac::func testWrongTokenFailsAtDeviceHmac() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-authenticate-t-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate().t(_:)#nested_function#func t(_ s: String)`
### MibleSession.authenticate().t(_:)（nested_function）
**所属类型：** `MibleSession.authenticate()`
**完整签名：** `func t(_ s: String)`
**起止行：** 172–175
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 以毫秒前缀输出认证阶段日志。
**输入参数：** _ s: String
**返回值与错误：** 读 uptime 差值转整数毫秒；格式化后调用 trace。
**实现流程：** 读 uptime 差值转整数毫秒；格式化后调用 trace。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 调用外部 trace 闭包。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** trace nil 时无输出；捕获 started。
**算法及性能：** trace nil 时无输出；捕获 started。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；没有可确认的函数级测试关联；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws`
**语法位置：** `t(_:)`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** started uptime 与 trace 属性。
**闭包输入输出：** _ s: String → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-miblesession-recvauthresponse-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.recvAuthResponse()#method#private func recvAuthResponse() async throws -> [UInt8]?`
### MibleSession.recvAuthResponse()（method）
**所属类型：** `MibleSession`
**完整签名：** `private func recvAuthResponse() async throws -> [UInt8]?`
**起止行：** 327–346
**访问级别：** private
**功能与设计目的：** 收取认证响应的内联帧或多帧。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 读 authData 3 秒；短帧 nil；type 0x02 回 keepAlive 并去掉前四字节；type 0x00 解析受 maxFrames 限制的帧数，发 RCV_RDY、拼各帧 payload、发 RCV_OK。
**实现流程：** 读 authData 3 秒；短帧 nil；type 0x02 回 keepAlive 并去掉前四字节；type 0x00 解析受 maxFrames 限制的帧数，发 RCV_RDY、拼各帧 payload、发 RCV_OK。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?
**状态与副作用：** GATT 写入与本地数组。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 不支持格式 nil；读超时返回 nil。
**算法及性能：** 不支持格式 nil；读超时返回 nil。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-setupcommandchannel-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.setupCommandChannel()#method#private func setupCommandChannel() async throws`
### MibleSession.setupCommandChannel()（method）
**所属类型：** `MibleSession`
**完整签名：** `private func setupCommandChannel() async throws`
**起止行：** 350–359
**访问级别：** private
**功能与设计目的：** 重置命令计数并清理登录后遗留推送。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 清 send/device counters 与 MIoT seq；睡眠 500ms；依次 drainPendingPushes、drainDevicePush。
**实现流程：** 清 send/device counters 与 MIoT seq；睡眠 500ms；依次 drainPendingPushes、drainDevicePush。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainDevicePush()#method#private func drainDevicePush() async throws；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainPendingPushes()#method#private func drainPendingPushes() async throws -> Int
**状态与副作用：** 更新计数器并消费通知。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 需认证握手完成后调用。
**算法及性能：** 需认证握手完成后调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-draindevicepush-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainDevicePush()#method#private func drainDevicePush() async throws`
### MibleSession.drainDevicePush()（method）
**所属类型：** `MibleSession`
**完整签名：** `private func drainDevicePush() async throws`
**起止行：** 362–383
**访问级别：** private
**功能与设计目的：** 在认证后限时清理设备主动推送。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 最多 60 次且 6 秒 deadline；多帧按帧数 ACK/读完/RCV_OK；内联帧 keepAlive 后 decrypt/parse 并 await onPush。
**实现流程：** 最多 60 次且 6 秒 deadline；多帧按帧数 ACK/读完/RCV_OK；内联帧 keepAlive 后 decrypt/parse 并 await onPush。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.setupCommandChannel()#method#private func setupCommandChannel() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decrypt(_:)#method#private func decrypt(_ data: [UInt8]) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.parse(_:)#method#public static func parse(_ pt: [UInt8]) -> MiotMessage?
**状态与副作用：** 发送控制通知、消费队列、回调推送。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 每读受 deadline/0.8秒限制；最多 60 条首帧。
**算法及性能：** 每读受 deadline/0.8秒限制；最多 60 条首帧。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-drainpendingpushes-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainPendingPushes()#method#private func drainPendingPushes() async throws -> Int`
### MibleSession.drainPendingPushes()（method）
**所属类型：** `MibleSession`
**完整签名：** `private func drainPendingPushes() async throws -> Int`
**起止行：** 386–409
**访问级别：** private
**功能与设计目的：** 在发送命令前尽快清空待处理推送。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 6 秒内以 1ms 读；内联帧 ACK/解密/parse/回调；多帧依计数收包并结束 ACK；返回 drained。
**实现流程：** 6 秒内以 1ms 读；内联帧 ACK/解密/parse/回调；多帧依计数收包并结束 ACK；返回 drained。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.setupCommandChannel()#method#private func setupCommandChannel() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decrypt(_:)#method#private func decrypt(_ data: [UInt8]) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.parse(_:)#method#public static func parse(_ pt: [UInt8]) -> MiotMessage?
**状态与副作用：** 消费通知、写确认并调用 onPush。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 多帧单次读不超过剩余 deadline 或 2 秒。
**算法及性能：** 多帧单次读不超过剩余 deadline 或 2 秒。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`
### MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)（method）
**所属类型：** `MibleSession`
**完整签名：** `public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`
**起止行：** 412–430
**访问级别：** public
**功能与设计目的：** 串行执行一条 MIoT GET/SET 并等待匹配响应。
**输入参数：** siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil
**返回值与错误：** acquire commandMutex；defer release；检查取消和认证；清推送；取并递增 seq；buildCommand；sendEncrypted 失败 nil；否则 receiveResponse。
**实现流程：** acquire commandMutex；defer release；检查取消和认证；清推送；取并递增 seq；buildCommand；sendEncrypted 失败 nil；否则 receiveResponse。
**调用关系：** 直接调用者 Symbol_ID：未找到 CSV 直接调用者记录；实际关系未确认；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainPendingPushes()#method#private func drainPendingPushes() async throws -> Int；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)#method#private func receiveResponse(siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool；src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.buildCommand(seq:siid:piid:value:)#method#public static func buildCommand(seq: UInt8, siid: UInt8, piid: UInt16, value: UInt32?) -> [UInt8]
**状态与副作用：** 占用互斥锁、更新序号、发送/接收 GATT 数据。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** value nil 表 GET；超时返回 nil；认证前抛 notAuthenticated。
**算法及性能：** value nil 表 GET；超时返回 nil；认证前抛 notAuthenticated。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testBadTagDoesNotAdvanceDeviceCounter::func testBadTagDoesNotAdvanceDeviceCounter() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadReleasesCommandMutex::func testCancelledReadReleasesCommandMutex() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testEmptyPortSwitchPushIsDeliveredWhileReading::func testEmptyPortSwitchPushIsDeliveredWhileReading() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testFullAuthAndGet::func testFullAuthAndGet() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testIgnoresWrongSequenceAndResponseType::func testIgnoresWrongSequenceAndResponseType() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testLateResponseDoesNotSatisfyTheNextCommand::func testLateResponseDoesNotSatisfyTheNextCommand() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testMultiFrameReadRespectsCommandDeadline::func testMultiFrameReadRespectsCommandDeadline() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testPortPushIsParsedAndDeliveredWhileReading::func testPortPushIsParsedAndDeliveredWhileReading() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testSetAckReturnsImmediatelyWithoutOneSecondWait::func testSetAckReturnsImmediatelyWithoutOneSecondWait() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testSetDoesNotAcceptGetResultAsAcknowledgement::func testSetDoesNotAcceptGetResultAsAcknowledgement() async throws`；`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testSetResultIsNotDeliveredAsPushOrGetError::func testSetResultIsNotDeliveredAsPushOrGetError() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-defer-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:).$defer#nested_function#defer`
### MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:).$defer（nested_function）
**所属类型：** `MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)`
**完整签名：** `defer`
**起止行：** 415–415
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 确保 sendCommand 所有退出路径释放命令互斥锁。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 函数退出时调用 commandMutex.release。
**实现流程：** 函数退出时调用 commandMutex.release。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 解锁/唤醒下一等待命令。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 覆盖 return、throw 与正常退出。
**算法及性能：** 覆盖 return、throw 与正常退出。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`
**语法位置：** `$defer`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** 父实现体中的 self、通道状态或局部变量。
**闭包输入输出：** 源码闭包参数 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-miblesession-receiveresponse-siid-piid-seq-isset-timeout-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)#method#private func receiveResponse(siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval) async throws -> MiotMessage?`
### MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func receiveResponse(siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval) async throws -> MiotMessage?`
**起止行：** 432–454
**访问级别：** private
**功能与设计目的：** 按 deadline 读取并筛选指定命令响应。
**输入参数：** siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval
**返回值与错误：** 以 uptime 建截止时间；每次最多等待 3 秒；读取并 decodeInline；仅匹配 seq/siid/piid；GET 接受 GetResult，SET 接受 SetAck/SetResult；其他 push 交 onPush。
**实现流程：** 以 uptime 建截止时间；每次最多等待 3 秒；读取并 decodeInline；仅匹配 seq/siid/piid；GET 接受 GetResult，SET 接受 SetAck/SetResult；其他 push 交 onPush。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decodeInline(_:deadline:)#method#private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?
**状态与副作用：** 消费通知并可能回调。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** deadline 到返回 nil；错误传播；其他序号/类型继续等。
**算法及性能：** deadline 到返回 nil；错误传播；其他序号/类型继续等。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-decodeinline-deadline-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decodeInline(_:deadline:)#method#private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?`
### MibleSession.decodeInline(_:deadline:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?`
**起止行：** 457–478
**访问级别：** private
**功能与设计目的：** 解码单帧或多帧 cmd_recv 数据。
**输入参数：** _ data: [UInt8], deadline: TimeInterval
**返回值与错误：** 0x02 回 keepAlive 并解密 payload；0x00 解析 maxFrames 计数、发 RCV_RDY、在 deadline 内拼帧、发 RCV_OK、解密并 MiotCodec.parse；其他 nil。
**实现流程：** 0x02 回 keepAlive 并解密 payload；0x00 解析 maxFrames 计数、发 RCV_RDY、在 deadline 内拼帧、发 RCV_OK、解密并 MiotCodec.parse；其他 nil。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)#method#private func receiveResponse(siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval) async throws -> MiotMessage?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decrypt(_:)#method#private func decrypt(_ data: [UInt8]) -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#MiotCodec.parse(_:)#method#public static func parse(_ pt: [UInt8]) -> MiotMessage?
**状态与副作用：** 写确认、读取队列并分配缓冲。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 截断/空帧/解密失败 nil；读遵守给定 deadline。
**算法及性能：** 截断/空帧/解密失败 nil；读遵守给定 deadline。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-sendencrypted-writedeadline-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool`
### MibleSession.sendEncrypted(_:writeDeadline:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool`
**起止行：** 480–497
**访问级别：** private
**功能与设计目的：** 执行发送握手后加密并发送明文。
**输入参数：** _ plaintext: [UInt8], writeDeadline: Date?
**返回值与错误：** 检查可选写期限；清 cmdSend 队列；发 CMD_CLEAR 并等 RCV_RDY；再次查期限；encrypt 后发送；等 RCV_OK 并返回比较结果。
**实现流程：** 检查可选写期限；清 cmdSend 队列；发 CMD_CLEAR 并等 RCV_RDY；再次查期限；encrypt 后发送；等 RCV_OK 并返回比较结果。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)#method#public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.encrypt(_:)#method#private func encrypt(_ plaintext: [UInt8]) throws -> [UInt8]；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?
**状态与副作用：** 清通知队列、GATT 写入/读取、推进发送计数。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 握手任一步无预期回应 false；deadline 到抛 timeout；取消传播。
**算法及性能：** 握手任一步无预期回应 false；deadline 到抛 timeout；取消传播。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-sendencrypted-writedeadline-requiretimetowrite-nested-function-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:).requireTimeToWrite()#nested_function#func requireTimeToWrite() throws`
### MibleSession.sendEncrypted(_:writeDeadline:).requireTimeToWrite()（nested_function）
**所属类型：** `MibleSession.sendEncrypted(_:writeDeadline:)`
**完整签名：** `func requireTimeToWrite() throws`
**起止行：** 481–485
**访问级别：** 局部函数/清理体，仅在父实现体作用域可见
**功能与设计目的：** 在发送操作前执行可选期限与取消判断。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 期限 nil 直接通过；否则检查取消并比较 Date.now，逾期抛 timeout。
**实现流程：** 期限 nil 直接通过；否则检查取消并比较 Date.now，逾期抛 timeout。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 无状态变化。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 由 sendEncrypted 在清队列和加密前调用。
**算法及性能：** 由 sendEncrypted 在清队列和加密前调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool`
**语法位置：** `requireTimeToWrite()`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** 可选 writeDeadline。
**闭包输入输出：** 源码闭包参数 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-miblesession-encrypt-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.encrypt(_:)#method#private func encrypt(_ plaintext: [UInt8]) throws -> [UInt8]`
### MibleSession.encrypt(_:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func encrypt(_ plaintext: [UInt8]) throws -> [UInt8]`
**起止行：** 502–509
**访问级别：** private
**功能与设计目的：** 按 app key/IV 与发送计数器生成 CCM 密文。
**输入参数：** _ plaintext: [UInt8]
**返回值与错误：** 取 sendIt；构造低位优先计数 byte 与 nonce；AESCCM.seal(tag 4)；成功后 sendIt wrapping increment；返回计数低两字节+密文+tag。
**实现流程：** 取 sendIt；构造低位优先计数 byte 与 nonce；AESCCM.seal(tag 4)；成功后 sendIt wrapping increment；返回计数低两字节+密文+tag。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.seal(key:nonce:plaintext:aad:tagLength:)#method#public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])
**状态与副作用：** 推进 sendIt；分配密码学缓冲。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** CCM 参数错误传播；只有 seal 成功才推进计数。
**算法及性能：** CCM 参数错误传播；只有 seal 成功才推进计数。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-decrypt-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decrypt(_:)#method#private func decrypt(_ data: [UInt8]) -> [UInt8]?`
### MibleSession.decrypt(_:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func decrypt(_ data: [UInt8]) -> [UInt8]?`
**起止行：** 512–531
**访问级别：** private
**功能与设计目的：** 按设备计数器解密并验证 CCM tag。
**输入参数：** _ data: [UInt8]
**返回值与错误：** 要求至少 6 bytes；读低 16 位并检测回绕；构 nonce；拆密文/tag；AESCCM.open 失败 nil；成功后提交 devItHi/lastDevItLo 并返回明文。
**实现流程：** 要求至少 6 bytes；读低 16 位并检测回绕；构 nonce；拆密文/tag；AESCCM.open 失败 nil；成功后提交 devItHi/lastDevItLo 并返回明文。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decodeInline(_:deadline:)#method#private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainDevicePush()#method#private func drainDevicePush() async throws；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainPendingPushes()#method#private func drainPendingPushes() async throws -> Int；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#AESCCM.open(key:nonce:ciphertext:tag:aad:)#method#public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]
**状态与副作用：** 认证成功才更新设备接收计数。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 短帧/tag 失败 nil；不可信帧不会推进计数。
**算法及性能：** 短帧/tag 失败 nil；不可信帧不会推进计数。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-read-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.read(_:_:)#method#private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?`
### MibleSession.read(_:_:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?`
**起止行：** 535–538
**访问级别：** private
**功能与设计目的：** 从指定通道 NotifyQueue 读取至多等待 timeout 秒。
**输入参数：** _ ch: MibleChannel, _ timeout: TimeInterval
**返回值与错误：** 无队列 nil；否则 await q.read(timeout:)。
**实现流程：** 无队列 nil；否则 await q.read(timeout:)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.decodeInline(_:deadline:)#method#private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainDevicePush()#method#private func drainDevicePush() async throws；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.drainPendingPushes()#method#private func drainPendingPushes() async throws -> Int；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)#method#private func receiveResponse(siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval) async throws -> MiotMessage?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.recvAuthResponse()#method#private func recvAuthResponse() async throws -> [UInt8]?；src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.sendEncrypted(_:writeDeadline:)#method#private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 挂起当前任务。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 取消错误传播；队列内部以 10ms 轮询。
**算法及性能：** 取消错误传播；队列内部以 10ms 轮询。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前测试源码标识：`src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift::MibleSessionTests::testCancelledReadPreservesQueuedNotification::func testCancelledReadPreservesQueuedNotification() async throws`；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-randombytes-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.randomBytes(_:)#method#private func randomBytes(_ n: Int) -> [UInt8]`
### MibleSession.randomBytes(_:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func randomBytes(_ n: Int) -> [UInt8]`
**起止行：** 540–542
**访问级别：** private
**功能与设计目的：** 生成 n 个独立随机 byte。
**输入参数：** _ n: Int
**返回值与错误：** 对 0..<n 每项调用 UInt8.random(0...255)。
**实现流程：** 对 0..<n 每项调用 UInt8.random(0...255)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.randomBytes(_:).closure@0-n-map#closure#closure()#callsite#(0..<n).map
**状态与副作用：** 系统随机数调用并分配数组。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** n≤0 返回空数组；O(n)。
**算法及性能：** n≤0 返回空数组；O(n)。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。

<a id="sym-miblesession-miblesession-randombytes-closure-0-n-map-closure-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.randomBytes(_:).closure@0-n-map#closure#closure()#callsite#(0..<n).map`
### MibleSession.randomBytes(_:).closure@0-n-map（closure）
**所属类型：** `MibleSession.randomBytes(_:)`
**完整签名：** `closure()`
**起止行：** 541–541
**访问级别：** private
**功能与设计目的：** 为当前 map 位置生成一个随机 UInt8。
**输入参数：** 无显式参数；读取会话/队列状态
**返回值与错误：** 调用 UInt8.random(0...255)。
**实现流程：** 调用 UInt8.random(0...255)。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.randomBytes(_:)#method#private func randomBytes(_ n: Int) -> [UInt8]；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 随机源读取。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 每个元素独立调用。
**算法及性能：** 每个元素独立调用。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
**父实现体：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.randomBytes(_:)#method#private func randomBytes(_ n: Int) -> [UInt8]`
**语法位置：** `0-n-map`
**触发条件：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。
**捕获值：** 无外部状态。
**闭包输入输出：** 源码闭包参数 → Void (implicit)。
**闭包状态变化：** 按实现体执行通知恢复、锁释放或随机值生成；捕获状态变化以父方法流程为准。

<a id="sym-miblesession-miblesession-constanttimeequals-method-sig1"></a>
**Symbol_ID：** `src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.constantTimeEquals(_:_:)#method#private func constantTimeEquals(_ a: [UInt8], _ b: [UInt8]) -> Bool`
### MibleSession.constantTimeEquals(_:_:)（method）
**所属类型：** `MibleSession`
**完整签名：** `private func constantTimeEquals(_ a: [UInt8], _ b: [UInt8]) -> Bool`
**起止行：** 544–549
**访问级别：** private
**功能与设计目的：** 长度相同时以累积 XOR 比较两 byte 数组。
**输入参数：** _ a: [UInt8], _ b: [UInt8]
**返回值与错误：** 长度不等立即 false；否则遍历全长 OR 累积差异，最终 diff==0。
**实现流程：** 长度不等立即 false；否则遍历全长 OR 累积差异，最终 diff==0。
**调用关系：** 直接调用者 Symbol_ID：src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#MibleSession.authenticate()#method#public func authenticate() async throws；被调者 Symbol_ID：未找到 CSV 直接被调者记录；实际关系未确认
**状态与副作用：** 局部 diff。
**并发及生命周期：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
**边界条件：** 长度差时早退；同长比较不因首个字节不同而提前结束。
**算法及性能：** 长度差时早退；同长比较不因首个字节不同而提前结束。
**需求及验证证据：** 需求编号：未找到当前 CSV 需求映射；当前索引未提供可定位的测试符号；本轮未运行 XCTest，执行状态未验证。
