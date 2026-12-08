<a id="sym-miblesession-miblesession-drainpendingpushes-method-sig1"></a>
# `MibleSession.drainPendingPushes()`

**签名：** `private func drainPendingPushes() async throws -> Int`<br>
**源码：** [MibleSession.swift:386–409](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L386-L409)

**职责：** 在发送命令前尽快清空待处理推送。
**结果：** 6 秒内以 1ms 读；内联帧 ACK/解密/parse/回调；多帧依计数收包并结束 ACK；返回 drained。
**状态 / 副作用：** 消费通知、写确认并调用 onPush。
**边界：** 多帧单次读不超过剩余 deadline 或 2 秒。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["6 秒内以 1ms 读"]
    N1["内联帧 ACK/解密/parse/回调"]
    N2["多帧依计数收包并结束 ACK"]
    N3["返回 drained"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)](sendcommand-siid-piid-value-timeout-writedeadline.md#sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1)
- 调用者：[MibleSession.setupCommandChannel()](setupcommandchannel.md#sym-miblesession-miblesession-setupcommandchannel-method-sig1)
- 被调者：[MibleSession.decrypt(_:)](decrypt.md#sym-miblesession-miblesession-decrypt-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)
- 被调者：[MiotCodec.parse(_:)](../../../MIoT/MiotCodec/MiotCodec/parse.md#sym-miotcodec-miotcodec-parse-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)"]
    N0 --> THIS
    N1["MibleSession.setupCommandChannel()"]
    N1 --> THIS
    N2["MibleSession.decrypt(_:)"]
    THIS --> N2
    N3["MibleSession.read(_:_:)"]
    THIS --> N3
    N4["MiotCodec.parse(_:)"]
    THIS --> N4
    THIS["MibleSession.drainPendingPushes()"]
```
