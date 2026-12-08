<a id="sym-miblesession-notifyqueue-push-method-sig1"></a>
# `NotifyQueue.push(_:)`

**签名：** `func push(_ data: [UInt8])`<br>
**源码：** [MibleSession.swift:31–33](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L31-L33)

**职责：** 把通知字节同步追加到队列。

**流程：** 锁定、append、解锁。
**状态 / 副作用：** 修改 items。
**边界：** 线程同步由 NSLock 保证。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

**测试：** [testCancelledReadPreservesQueuedNotification · MibleSessionTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift)
