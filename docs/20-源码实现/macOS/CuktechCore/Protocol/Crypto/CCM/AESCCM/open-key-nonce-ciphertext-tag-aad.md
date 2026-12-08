<a id="sym-ccm-aesccm-open-key-nonce-ciphertext-tag-aad-method-sig1"></a>
# `AESCCM.open(key:nonce:ciphertext:tag:aad:)`

**签名：** `public static func open( key: [UInt8], nonce: [UInt8], ciphertext: [UInt8], tag: [UInt8], aad: [UInt8] = [] ) throws -> [UInt8]`<br>
**源码：** [CCM.swift:43–73](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L43-L73)

**职责：** 执行 CCM 解密并认证 tag。
**结果：** validate；构造 AES；反屏蔽 tag；CTR 解密；重算 MAC；累积 XOR 差异，非零抛 AuthenticationFailure。
**状态 / 副作用：** 分配明文及临时块。
**边界：** 认证失败不返回明文；错误参数抛 InvalidParameter。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["validate"]
    N1["构造 AES"]
    N2["反屏蔽 tag"]
    N3["CTR 解密"]
    N4["重算 MAC"]
    N5["累积 XOR 差异，非零抛 AuthenticationFailure"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[MibleSession.decrypt(_:)](../../MibleSession/MibleSession/decrypt.md#sym-miblesession-miblesession-decrypt-method-sig1)
- 被调者：[AESCCM.counterBlock(nonce:l:counter:)](counterblock-nonce-l-counter.md#sym-ccm-aesccm-counterblock-nonce-l-counter-method-sig1)
- 被调者：[AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)](mactag-aes-nonce-aad-message-l-taglength.md#sym-ccm-aesccm-mactag-aes-nonce-aad-message-l-taglength-method-sig1)
- 被调者：[AESCCM.validate(keyLength:nonce:tagLength:messageLength:)](validate-keylength-nonce-taglength-messagelength.md#sym-ccm-aesccm-validate-keylength-nonce-taglength-messagelength-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.decrypt(_:)"]
    N0 --> THIS
    N1["AESCCM.counterBlock(nonce:l:counter:)"]
    THIS --> N1
    N2["AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)"]
    THIS --> N2
    N3["AESCCM.validate(keyLength:nonce:tagLength:messageLength:)"]
    THIS --> N3
    THIS["AESCCM.open(key:nonce:ciphertext:tag:aad:)"]
```
