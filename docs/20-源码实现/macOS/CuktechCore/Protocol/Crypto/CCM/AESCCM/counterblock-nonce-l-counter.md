<a id="sym-ccm-aesccm-counterblock-nonce-l-counter-method-sig1"></a>
# `AESCCM.counterBlock(nonce:l:counter:)`

**签名：** `private static func counterBlock(nonce: [UInt8], l: Int, counter: UInt64) -> [UInt8]`<br>
**源码：** [CCM.swift:111–121](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L111-L121)

**职责：** 编码 CCM 计数器块 Ai。
**结果：** 首 byte 为 L−1；复制 nonce；将 counter 按 L byte 大端写尾部。
**状态 / 副作用：** 分配 16-byte block。
**边界：** 计数范围受 validate 的 L 限制；O(16)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["首 byte 为 L−1"]
    N1["复制 nonce"]
    N2["将 counter 按 L byte 大端写尾部"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[AESCCM.open(key:nonce:ciphertext:tag:aad:)](open-key-nonce-ciphertext-tag-aad.md#sym-ccm-aesccm-open-key-nonce-ciphertext-tag-aad-method-sig1)
- 调用者：[AESCCM.seal(key:nonce:plaintext:aad:tagLength:)](seal-key-nonce-plaintext-aad-taglength.md#sym-ccm-aesccm-seal-key-nonce-plaintext-aad-taglength-method-sig1)

```mermaid
flowchart LR
    N0["AESCCM.open(key:nonce:ciphertext:tag:aad:)"]
    N0 --> THIS
    N1["AESCCM.seal(key:nonce:plaintext:aad:tagLength:)"]
    N1 --> THIS
    THIS["AESCCM.counterBlock(nonce:l:counter:)"]
```
