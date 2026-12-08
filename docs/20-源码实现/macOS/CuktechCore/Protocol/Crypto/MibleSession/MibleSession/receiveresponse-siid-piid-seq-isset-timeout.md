<a id="sym-miblesession-miblesession-receiveresponse-siid-piid-seq-isset-timeout-method-sig1"></a>
# `MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)`

**签名：** `private func receiveResponse(siid: UInt8, piid: UInt16, seq: UInt8, isSet: Bool, timeout: TimeInterval) async throws -> MiotMessage?`<br>
**源码：** [MibleSession.swift:432–454](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L432-L454)

**职责：** 按 deadline 读取并筛选指定命令响应。
**结果：** 以 uptime 建截止时间；每次最多等待 3 秒；读取并 decodeInline；仅匹配 seq/siid/piid；GET 接受 GetResult，SET 接受 SetAck/SetResult；其他 push 交 onPush。
**状态 / 副作用：** 消费通知并可能回调。
**边界：** deadline 到返回 nil；错误传播；其他序号/类型继续等。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["以 uptime 建截止时间"]
    N1["每次最多等待 3 秒"]
    N2["读取并 decodeInline"]
    N3["仅匹配 seq/siid/piid"]
    N4["GET 接受 GetResult，SET 接受 SetAck/SetResult"]
    N5["其他 push 交 onPush"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)](sendcommand-siid-piid-value-timeout-writedeadline.md#sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1)
- 被调者：[MibleSession.decodeInline(_:deadline:)](decodeinline-deadline.md#sym-miblesession-miblesession-decodeinline-deadline-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)"]
    N0 --> THIS
    N1["MibleSession.decodeInline(_:deadline:)"]
    THIS --> N1
    N2["MibleSession.read(_:_:)"]
    THIS --> N2
    THIS["MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)"]
```
