<a id="sym-ccm-aesccm-validate-keylength-nonce-taglength-messagelength-method-sig1"></a>
# `AESCCM.validate(keyLength:nonce:tagLength:messageLength:)`

**签名：** `private static func validate(keyLength: Int, nonce: [UInt8], tagLength: Int, messageLength: Int) throws -> Int`<br>
**源码：** [CCM.swift:77–89](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L77-L89)

**职责：** 校验 CCM 密钥、nonce、tag 与消息长度并返回 L。
**结果：** 接受 AES key 16/24/32；nonce 7…13；tag 4…16 且偶数；L=15−nonce.count 必须 2…8；检查 message length 可由 L byte 表示。
**边界：** 任一条件失败抛 InvalidParameter。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["接受 AES key 16/24/32"]
    N1["nonce 7…13"]
    N2["tag 4…16 且偶数"]
    N3["L=15−nonce.count 必须 2…8"]
    N4["检查 message length 可由 L byte 表示"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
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
    THIS["AESCCM.validate(keyLength:nonce:tagLength:messageLength:)"]
```
