<a id="sym-miblesession-miblesession-read-method-sig1"></a>
# `MibleSession.read(_:_:)`

**签名：** `private func read(_ ch: MibleChannel, _ timeout: TimeInterval) async throws -> [UInt8]?`<br>
**源码：** [MibleSession.swift:535–538](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L535-L538)

**职责：** 从指定通道 NotifyQueue 读取至多等待 timeout 秒。
**结果：** 无队列 nil；否则 await q.read(timeout:)。
**状态 / 副作用：** 挂起当前任务。
**边界：** 取消错误传播；队列内部以 10ms 轮询。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

## 相关实现
- 调用者：[MibleSession.authenticate()](authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
- 调用者：[MibleSession.decodeInline(_:deadline:)](decodeinline-deadline.md#sym-miblesession-miblesession-decodeinline-deadline-method-sig1)
- 调用者：[MibleSession.drainDevicePush()](draindevicepush.md#sym-miblesession-miblesession-draindevicepush-method-sig1)
- 调用者：[MibleSession.drainPendingPushes()](drainpendingpushes.md#sym-miblesession-miblesession-drainpendingpushes-method-sig1)
- 调用者：[MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)](receiveresponse-siid-piid-seq-isset-timeout.md#sym-miblesession-miblesession-receiveresponse-siid-piid-seq-isset-timeout-method-sig1)
- 调用者：[MibleSession.recvAuthResponse()](recvauthresponse.md#sym-miblesession-miblesession-recvauthresponse-method-sig1)
- 调用者：[MibleSession.sendEncrypted(_:writeDeadline:)](sendencrypted-writedeadline.md#sym-miblesession-miblesession-sendencrypted-writedeadline-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.authenticate()"]
    N0 --> THIS
    N1["MibleSession.decodeInline(_:deadline:)"]
    N1 --> THIS
    N2["MibleSession.drainDevicePush()"]
    N2 --> THIS
    N3["MibleSession.drainPendingPushes()"]
    N3 --> THIS
    N4["MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)"]
    N4 --> THIS
    N5["MibleSession.recvAuthResponse()"]
    N5 --> THIS
    N6["MibleSession.sendEncrypted(_:writeDeadline:)"]
    N6 --> THIS
    THIS["MibleSession.read(_:_:)"]
```

**测试：** [testCancelledReadPreservesQueuedNotification · MibleSessionTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift)
