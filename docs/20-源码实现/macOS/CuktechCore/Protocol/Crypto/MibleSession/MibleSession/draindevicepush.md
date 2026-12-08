<a id="sym-miblesession-miblesession-draindevicepush-method-sig1"></a>
# `MibleSession.drainDevicePush()`

**签名：** `private func drainDevicePush() async throws`<br>
**源码：** [MibleSession.swift:362–383](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L362-L383)

**职责：** 在认证后限时清理设备主动推送。
**状态 / 副作用：** 发送控制通知、消费队列、回调推送。
**边界：** 每读受 deadline/0.8秒限制；最多 60 条首帧。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["最多 60 次且 6 秒 deadline"]
    N1["多帧按帧数 ACK/读完/RCV_OK"]
    N2["内联帧 keepAlive 后 decrypt/parse 并 await onPush"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[MibleSession.setupCommandChannel()](setupcommandchannel.md#sym-miblesession-miblesession-setupcommandchannel-method-sig1)
- 被调者：[MibleSession.decrypt(_:)](decrypt.md#sym-miblesession-miblesession-decrypt-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)
- 被调者：[MiotCodec.parse(_:)](../../../MIoT/MiotCodec/MiotCodec/parse.md#sym-miotcodec-miotcodec-parse-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.setupCommandChannel()"]
    N0 --> THIS
    N1["MibleSession.decrypt(_:)"]
    THIS --> N1
    N2["MibleSession.read(_:_:)"]
    THIS --> N2
    N3["MiotCodec.parse(_:)"]
    THIS --> N3
    THIS["MibleSession.drainDevicePush()"]
```
