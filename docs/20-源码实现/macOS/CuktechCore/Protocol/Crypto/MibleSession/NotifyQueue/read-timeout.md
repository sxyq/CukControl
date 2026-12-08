<a id="sym-miblesession-notifyqueue-read-timeout-method-sig1"></a>
# `NotifyQueue.read(timeout:)`

**签名：** `func read(timeout: TimeInterval) async throws -> [UInt8]?`<br>
**源码：** [MibleSession.swift:54–62](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L54-L62)

**职责：** 异步轮询通知直到可取、超时或取消。
**结果：** 用 systemUptime 建 deadline；循环 checkCancellation、pop；超时 nil；否则 sleep 10ms。
**状态 / 副作用：** 任务挂起/恢复。
**边界：** 精度约 10ms；取消抛 CancellationError。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["用 systemUptime 建 deadline"]
    N1["循环 checkCancellation、pop"]
    N2["超时 nil"]
    N3["否则 sleep 10ms"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[NotifyQueue.pop()](pop.md#sym-miblesession-notifyqueue-pop-method-sig1)

**测试：** [testCancelledReadPreservesQueuedNotification · MibleSessionTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift)
