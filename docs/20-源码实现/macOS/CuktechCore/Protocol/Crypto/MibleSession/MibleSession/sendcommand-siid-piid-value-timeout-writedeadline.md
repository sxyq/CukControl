<a id="sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1"></a>
# `MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)`

**签名：** `public func sendCommand(siid: UInt8, piid: UInt16, value: UInt32? = nil, timeout: TimeInterval = 8.0, writeDeadline: Date? = nil) async throws -> MiotMessage?`<br>
**源码：** [MibleSession.swift:412–430](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L412-L430)

**职责：** 串行执行一条 MIoT GET/SET 并等待匹配响应。
**结果：** acquire commandMutex；defer release；检查取消和认证；清推送；取并递增 seq；buildCommand；sendEncrypted 失败 nil；否则 receiveResponse。
**状态 / 副作用：** 占用互斥锁、更新序号、发送/接收 GATT 数据。
**边界：** value nil 表 GET；超时返回 nil；认证前抛 notAuthenticated。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["acquire commandMutex"]
    N1["defer release"]
    N2["检查取消和认证"]
    N3["清推送"]
    N4["取并递增 seq"]
    N5["buildCommand"]
    N6["sendEncrypted 失败 nil"]
    N7["否则 receiveResponse"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 相关实现
- 被调者：[MibleSession.drainPendingPushes()](drainpendingpushes.md#sym-miblesession-miblesession-drainpendingpushes-method-sig1)
- 被调者：[MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)](receiveresponse-siid-piid-seq-isset-timeout.md#sym-miblesession-miblesession-receiveresponse-siid-piid-seq-isset-timeout-method-sig1)
- 被调者：[MibleSession.sendEncrypted(_:writeDeadline:)](sendencrypted-writedeadline.md#sym-miblesession-miblesession-sendencrypted-writedeadline-method-sig1)
- 被调者：[MiotCodec.buildCommand(seq:siid:piid:value:)](../../../MIoT/MiotCodec/MiotCodec/buildcommand-seq-siid-piid-value.md#sym-miotcodec-miotcodec-buildcommand-seq-siid-piid-value-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.drainPendingPushes()"]
    THIS --> N0
    N1["MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)"]
    THIS --> N1
    N2["MibleSession.sendEncrypted(_:writeDeadline:)"]
    THIS --> N2
    N3["MiotCodec.buildCommand(seq:siid:piid:value:)"]
    THIS --> N3
    THIS["MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)"]
```
