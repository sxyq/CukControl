<a id="sym-miblesession-miblesession-decrypt-method-sig1"></a>
# `MibleSession.decrypt(_:)`

**签名：** `private func decrypt(_ data: [UInt8]) -> [UInt8]?`<br>
**源码：** [MibleSession.swift:512–531](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L512-L531)

**职责：** 按设备计数器解密并验证 CCM tag。
**结果：** 要求至少 6 bytes；读低 16 位并检测回绕；构 nonce；拆密文/tag；AESCCM.open 失败 nil；成功后提交 devItHi/lastDevItLo 并返回明文。
**状态 / 副作用：** 认证成功才更新设备接收计数。
**边界：** 短帧/tag 失败 nil；不可信帧不会推进计数。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["要求至少 6 bytes"]
    N1["读低 16 位并检测回绕"]
    N2["构 nonce"]
    N3["拆密文/tag"]
    N4["AESCCM.open 失败 nil"]
    N5["成功后提交 devItHi/lastDevItLo 并返回明文"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[MibleSession.decodeInline(_:deadline:)](decodeinline-deadline.md#sym-miblesession-miblesession-decodeinline-deadline-method-sig1)
- 调用者：[MibleSession.drainDevicePush()](draindevicepush.md#sym-miblesession-miblesession-draindevicepush-method-sig1)
- 调用者：[MibleSession.drainPendingPushes()](drainpendingpushes.md#sym-miblesession-miblesession-drainpendingpushes-method-sig1)
- 被调者：[AESCCM.open(key:nonce:ciphertext:tag:aad:)](../../CCM/AESCCM/open-key-nonce-ciphertext-tag-aad.md#sym-ccm-aesccm-open-key-nonce-ciphertext-tag-aad-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.decodeInline(_:deadline:)"]
    N0 --> THIS
    N1["MibleSession.drainDevicePush()"]
    N1 --> THIS
    N2["MibleSession.drainPendingPushes()"]
    N2 --> THIS
    N3["AESCCM.open(key:nonce:ciphertext:tag:aad:)"]
    THIS --> N3
    THIS["MibleSession.decrypt(_:)"]
```
