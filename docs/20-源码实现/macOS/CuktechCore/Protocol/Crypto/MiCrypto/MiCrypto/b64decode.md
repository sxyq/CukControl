<a id="sym-micrypto-micrypto-b64decode-method-sig1"></a>
# `MiCrypto.b64Decode(_:)`

**签名：** `public static func b64Decode(_ text: String?) -> [UInt8]?`<br>
**源码：** [MiCrypto.swift:51–60](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L51-L60)

**职责：** 解码允许缺填充及 URL-safe 字母表的 Base64。
**结果：** nil 转空串、trim；空串返回空数组；补齐到 4 倍数；先标准解码再替换 -/_ 重试；失败 nil。
**状态 / 副作用：** 创建临时字符串和 Data。
**边界：** 不处理其他非 Base64 字符；空输入成功返回空字节。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["nil 转空串、trim"]
    N1["空串返回空数组"]
    N2["补齐到 4 倍数"]
    N3["先标准解码再替换 -/_ 重试"]
    N4["失败 nil"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[MiCrypto.decryptRC4(signedNonceB64:payloadB64:)](decryptrc4-signednonceb64-payloadb64.md#sym-micrypto-micrypto-decryptrc4-signednonceb64-payloadb64-method-sig1)
- 调用者：[MiCrypto.encryptRC4(signedNonceB64:payload:)](encryptrc4-signednonceb64-payload.md#sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1)
- 调用者：[MiCrypto.keyToHex(_:)](keytohex.md#sym-micrypto-micrypto-keytohex-method-sig1)
- 调用者：[MiCrypto.signedNonce(ssecurity:nonce:)](signednonce-ssecurity-nonce.md#sym-micrypto-micrypto-signednonce-ssecurity-nonce-method-sig1)

```mermaid
flowchart LR
    N0["MiCrypto.decryptRC4(signedNonceB64:payloadB64:)"]
    N0 --> THIS
    N1["MiCrypto.encryptRC4(signedNonceB64:payload:)"]
    N1 --> THIS
    N2["MiCrypto.keyToHex(_:)"]
    N2 --> THIS
    N3["MiCrypto.signedNonce(ssecurity:nonce:)"]
    N3 --> THIS
    THIS["MiCrypto.b64Decode(_:)"]
```

**测试：** [testNonceShape · MiCryptoTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift)
