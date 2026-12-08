<a id="sym-miblesession-miblesession-sendencrypted-writedeadline-method-sig1"></a>
# `MibleSession.sendEncrypted(_:writeDeadline:)`

**签名：** `private func sendEncrypted(_ plaintext: [UInt8], writeDeadline: Date?) async throws -> Bool`<br>
**源码：** [MibleSession.swift:480–497](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L480-L497)

**职责：** 执行发送握手后加密并发送明文。
**结果：** 检查可选写期限；清 cmdSend 队列；发 CMD_CLEAR 并等 RCV_RDY；再次查期限；encrypt 后发送；等 RCV_OK 并返回比较结果。
**状态 / 副作用：** 清通知队列、GATT 写入/读取、推进发送计数。
**边界：** 握手任一步无预期回应 false；deadline 到抛 timeout；取消传播。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["检查可选写期限"]
    N1["清 cmdSend 队列"]
    N2["发 CMD_CLEAR 并等 RCV_RDY"]
    N3["再次查期限"]
    N4["encrypt 后发送"]
    N5["等 RCV_OK 并返回比较结果"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)](sendcommand-siid-piid-value-timeout-writedeadline.md#sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1)
- 被调者：[MibleSession.encrypt(_:)](encrypt.md#sym-miblesession-miblesession-encrypt-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)"]
    N0 --> THIS
    N1["MibleSession.encrypt(_:)"]
    THIS --> N1
    N2["MibleSession.read(_:_:)"]
    THIS --> N2
    THIS["MibleSession.sendEncrypted(_:writeDeadline:)"]
```
