<a id="sym-ccm-aesccm-seal-key-nonce-plaintext-aad-taglength-method-sig1"></a>
# `AESCCM.seal(key:nonce:plaintext:aad:tagLength:)`

**签名：** `public static func seal( key: [UInt8], nonce: [UInt8], plaintext: [UInt8], aad: [UInt8] = [], tagLength: Int = 4 ) throws -> (ciphertext: [UInt8], tag: [UInt8])`<br>
**源码：** [CCM.swift:14–40](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L14-L40)

**职责：** 执行 CCM 加密并生成独立 tag。
**结果：** validate 得 L；创建 AES；对明文/AAD 计算 MAC；用 counter 0 屏蔽 tag；counter 从 1 起生成 CTR keystream 并异或明文。
**状态 / 副作用：** 分配 ciphertext/tag/块数组。
**边界：** 不把 tag 拼进 ciphertext；校验错误抛 InvalidParameter；nonce/tag 约束由 validate。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["validate 得 L"]
    N1["创建 AES"]
    N2["对明文/AAD 计算 MAC"]
    N3["用 counter 0 屏蔽 tag"]
    N4["counter 从 1 起生成 CTR keystream 并异或明文"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[MibleSession.encrypt(_:)](../../MibleSession/MibleSession/encrypt.md#sym-miblesession-miblesession-encrypt-method-sig1)
- 被调者：[AESCCM.counterBlock(nonce:l:counter:)](counterblock-nonce-l-counter.md#sym-ccm-aesccm-counterblock-nonce-l-counter-method-sig1)
- 被调者：[AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)](mactag-aes-nonce-aad-message-l-taglength.md#sym-ccm-aesccm-mactag-aes-nonce-aad-message-l-taglength-method-sig1)
- 被调者：[AESCCM.validate(keyLength:nonce:tagLength:messageLength:)](validate-keylength-nonce-taglength-messagelength.md#sym-ccm-aesccm-validate-keylength-nonce-taglength-messagelength-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.encrypt(_:)"]
    N0 --> THIS
    N1["AESCCM.counterBlock(nonce:l:counter:)"]
    THIS --> N1
    N2["AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)"]
    THIS --> N2
    N3["AESCCM.validate(keyLength:nonce:tagLength:messageLength:)"]
    THIS --> N3
    THIS["AESCCM.seal(key:nonce:plaintext:aad:tagLength:)"]
```
