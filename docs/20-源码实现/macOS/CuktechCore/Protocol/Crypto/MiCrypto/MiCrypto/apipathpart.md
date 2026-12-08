<a id="sym-micrypto-micrypto-apipathpart-method-sig1"></a>
# `MiCrypto.apiPathPart(_:)`

**签名：** `public static func apiPathPart(_ url: String) -> String`<br>
**源码：** [MiCrypto.swift:116–126](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L116-L126)

**职责：** 提取签名算法使用的 URL path 部分。
**结果：** 取首个 com 之后片段；若再有 com 截在第二处；将 /app/ 替换为 /。
**状态 / 副作用：** 创建 substring/string。
**边界：** 找不到 com 原样返回；大小写敏感。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["取首个 com 之后片段"]
    N1["若再有 com 截在第二处"]
    N2["将 /app/ 替换为 /"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[MiCrypto.generateEncSignature(url:method:sn:params:)](generateencsignature-url-method-sn-params.md#sym-micrypto-micrypto-generateencsignature-url-method-sn-params-method-sig1)

**测试：** [testApiPathPart · MiCryptoTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift)
