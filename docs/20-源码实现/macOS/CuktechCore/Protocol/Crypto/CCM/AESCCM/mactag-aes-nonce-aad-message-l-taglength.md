<a id="sym-ccm-aesccm-mactag-aes-nonce-aad-message-l-taglength-method-sig1"></a>
# `AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)`

**签名：** `private static func macTag( aes: AES, nonce: [UInt8], aad: [UInt8], message: [UInt8], l: Int, tagLength: Int ) -> [UInt8]`<br>
**源码：** [CCM.swift:124–168](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L124-L168)

**职责：** 构造 AAD/明文 CBC-MAC 并返回 tag 前缀。
**结果：** 编码 AAD 长度前缀；附 AAD 并补齐；追加 message；以 AES(B0) 初始化；逐 16-byte 块 XOR 后 AES 加密；截取 tagLength。
**状态 / 副作用：** 分配缓冲与块数组。
**边界：** 空 AAD 不编码长度；每个最后块零补齐；O(AAD+message) AES blocks。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["编码 AAD 长度前缀"]
    N1["附 AAD 并补齐"]
    N2["追加 message"]
    N3["以 AES(B0) 初始化"]
    N4["逐 16-byte 块 XOR 后 AES 加密"]
    N5["截取 tagLength"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[AESCCM.open(key:nonce:ciphertext:tag:aad:)](open-key-nonce-ciphertext-tag-aad.md#sym-ccm-aesccm-open-key-nonce-ciphertext-tag-aad-method-sig1)
- 调用者：[AESCCM.seal(key:nonce:plaintext:aad:tagLength:)](seal-key-nonce-plaintext-aad-taglength.md#sym-ccm-aesccm-seal-key-nonce-plaintext-aad-taglength-method-sig1)
- 被调者：[AESCCM.b0(nonce:aadLength:messageLength:l:tagLength:)](b0-nonce-aadlength-messagelength-l-taglength.md#sym-ccm-aesccm-b0-nonce-aadlength-messagelength-l-taglength-method-sig1)

```mermaid
flowchart LR
    N0["AESCCM.open(key:nonce:ciphertext:tag:aad:)"]
    N0 --> THIS
    N1["AESCCM.seal(key:nonce:plaintext:aad:tagLength:)"]
    N1 --> THIS
    N2["AESCCM.b0(nonce:aadLength:messageLength:l:tagLength:)"]
    THIS --> N2
    THIS["AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)"]
```
