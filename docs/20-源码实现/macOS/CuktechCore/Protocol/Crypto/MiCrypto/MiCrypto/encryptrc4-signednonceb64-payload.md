<a id="sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1"></a>
# `MiCrypto.encryptRC4(signedNonceB64:payload:)`

**签名：** `public static func encryptRC4(signedNonceB64: String, payload: String) -> String?`<br>
**源码：** [MiCrypto.swift:102–105](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L102-L105)

**职责：** 用 signed nonce 密钥加密 UTF-8 payload 并 Base64。
**结果：** 解码 key；解码失败或空 key nil；RC4-drop1024(payload UTF-8)；Base64。
**状态 / 副作用：** 临时字节/字符串。
**边界：** 空 key nil；O(1024+n)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["解码 key"]
    N1["解码失败或空 key nil"]
    N2["RC4-drop1024(payload UTF-8)"]
    N3["Base64"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)](generateencparams-url-method-sn-nonce-params-ssecurity.md#sym-micrypto-micrypto-generateencparams-url-method-sn-nonce-params-ssecurity-method-sig1)
- 被调者：[MiCrypto.b64Decode(_:)](b64decode.md#sym-micrypto-micrypto-b64decode-method-sig1)
- 被调者：[MiCrypto.b64Encode(_:)](b64encode.md#sym-micrypto-micrypto-b64encode-method-sig1)
- 被调者：[MiCrypto.rc4Drop1024(key:data:)](rc4drop1024-key-data.md#sym-micrypto-micrypto-rc4drop1024-key-data-method-sig1)

```mermaid
flowchart LR
    N0["MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)"]
    N0 --> THIS
    N1["MiCrypto.b64Decode(_:)"]
    THIS --> N1
    N2["MiCrypto.b64Encode(_:)"]
    THIS --> N2
    N3["MiCrypto.rc4Drop1024(key:data:)"]
    THIS --> N3
    THIS["MiCrypto.encryptRC4(signedNonceB64:payload:)"]
```
