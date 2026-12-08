<a id="sym-miblesession-miblesession-encrypt-method-sig1"></a>
# `MibleSession.encrypt(_:)`

**签名：** `private func encrypt(_ plaintext: [UInt8]) throws -> [UInt8]`<br>
**源码：** [MibleSession.swift:502–509](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L502-L509)

**职责：** 按 app key/IV 与发送计数器生成 CCM 密文。
**结果：** 取 sendIt；构造低位优先计数 byte 与 nonce；AESCCM.seal(tag 4)；成功后 sendIt wrapping increment；返回计数低两字节+密文+tag。
**状态 / 副作用：** 推进 sendIt；分配密码学缓冲。
**边界：** CCM 参数错误传播；只有 seal 成功才推进计数。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["取 sendIt"]
    N1["构造低位优先计数 byte 与 nonce"]
    N2["AESCCM.seal(tag 4)"]
    N3["成功后 sendIt wrapping increment"]
    N4["返回计数低两字节+密文+tag"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[MibleSession.sendEncrypted(_:writeDeadline:)](sendencrypted-writedeadline.md#sym-miblesession-miblesession-sendencrypted-writedeadline-method-sig1)
- 被调者：[AESCCM.seal(key:nonce:plaintext:aad:tagLength:)](../../CCM/AESCCM/seal-key-nonce-plaintext-aad-taglength.md#sym-ccm-aesccm-seal-key-nonce-plaintext-aad-taglength-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.sendEncrypted(_:writeDeadline:)"]
    N0 --> THIS
    N1["AESCCM.seal(key:nonce:plaintext:aad:tagLength:)"]
    THIS --> N1
    THIS["MibleSession.encrypt(_:)"]
```
