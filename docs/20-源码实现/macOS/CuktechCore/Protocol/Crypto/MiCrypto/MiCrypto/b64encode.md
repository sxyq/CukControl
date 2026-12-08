<a id="sym-micrypto-micrypto-b64encode-method-sig1"></a>
# `MiCrypto.b64Encode(_:)`

**签名：** `public static func b64Encode(_ raw: [UInt8]) -> String`<br>
**源码：** [MiCrypto.swift:46–48](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L46-L48)

**职责：** 将 byte 数组编码为标准 Base64。
**结果：** 构造 Data 后调用 base64EncodedString。
**状态 / 副作用：** 分配 Data 和字符串。
**边界：** 标准字母表/填充；O(n)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[MiCrypto.encryptRC4(signedNonceB64:payload:)](encryptrc4-signednonceb64-payload.md#sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1)
- 调用者：[MiCrypto.generateEncSignature(url:method:sn:params:)](generateencsignature-url-method-sn-params.md#sym-micrypto-micrypto-generateencsignature-url-method-sn-params-method-sig1)
- 调用者：[MiCrypto.generateNonce(millis:)](generatenonce-millis.md#sym-micrypto-micrypto-generatenonce-millis-method-sig1)
- 调用者：[MiCrypto.signedNonce(ssecurity:nonce:)](signednonce-ssecurity-nonce.md#sym-micrypto-micrypto-signednonce-ssecurity-nonce-method-sig1)

```mermaid
flowchart LR
    N0["MiCrypto.encryptRC4(signedNonceB64:payload:)"]
    N0 --> THIS
    N1["MiCrypto.generateEncSignature(url:method:sn:params:)"]
    N1 --> THIS
    N2["MiCrypto.generateNonce(millis:)"]
    N2 --> THIS
    N3["MiCrypto.signedNonce(ssecurity:nonce:)"]
    N3 --> THIS
    THIS["MiCrypto.b64Encode(_:)"]
```

**测试：** [testKeyToHex · MiCryptoTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift)
