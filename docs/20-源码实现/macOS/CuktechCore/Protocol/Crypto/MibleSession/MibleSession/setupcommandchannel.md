<a id="sym-miblesession-miblesession-setupcommandchannel-method-sig1"></a>
# `MibleSession.setupCommandChannel()`

**签名：** `private func setupCommandChannel() async throws`<br>
**源码：** [MibleSession.swift:350–359](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L350-L359)

**职责：** 重置命令计数并清理登录后遗留推送。
**状态 / 副作用：** 更新计数器并消费通知。
**边界：** 需认证握手完成后调用。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["清 send/device counters 与 MIoT seq"]
    N1["睡眠 500ms"]
    N2["依次 drainPendingPushes、drainDevicePush"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[MibleSession.authenticate()](authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
- 被调者：[MibleSession.drainDevicePush()](draindevicepush.md#sym-miblesession-miblesession-draindevicepush-method-sig1)
- 被调者：[MibleSession.drainPendingPushes()](drainpendingpushes.md#sym-miblesession-miblesession-drainpendingpushes-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.authenticate()"]
    N0 --> THIS
    N1["MibleSession.drainDevicePush()"]
    THIS --> N1
    N2["MibleSession.drainPendingPushes()"]
    THIS --> N2
    THIS["MibleSession.setupCommandChannel()"]
```
