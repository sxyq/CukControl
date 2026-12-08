<a id="sym-micrypto-micrypto-generateencsignature-url-method-sn-params-method-sig1"></a>
# `MiCrypto.generateEncSignature(url:method:sn:params:)`

**签名：** `public static func generateEncSignature(url: String, method: String, sn: String, params: [(String, String)]) -> String`<br>
**源码：** [MiCrypto.swift:129–136](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L129-L136)

**职责：** 按顺序生成 SHA1 请求签名。
**结果：** METHOD 大写、apiPathPart、每个有序 k=v、sn 用 & 拼接；SHA1 后 Base64。
**状态 / 副作用：** 分配 parts/拼接串/摘要。
**边界：** 参数顺序参与签名；O(n) 加 SHA1。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)](generateencparams-url-method-sn-nonce-params-ssecurity.md#sym-micrypto-micrypto-generateencparams-url-method-sn-nonce-params-ssecurity-method-sig1)
- 被调者：[MiCrypto.apiPathPart(_:)](apipathpart.md#sym-micrypto-micrypto-apipathpart-method-sig1)
- 被调者：[MiCrypto.b64Encode(_:)](b64encode.md#sym-micrypto-micrypto-b64encode-method-sig1)

```mermaid
flowchart LR
    N0["MiCrypto.generateEncParams(url:method:sn:nonce:params:ssecurity:)"]
    N0 --> THIS
    N1["MiCrypto.apiPathPart(_:)"]
    THIS --> N1
    N2["MiCrypto.b64Encode(_:)"]
    THIS --> N2
    THIS["MiCrypto.generateEncSignature(url:method:sn:params:)"]
```

**测试：** [testEncSignature · MiCryptoTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift)
