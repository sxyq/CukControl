<a id="sym-micrypto-micrypto-generatenonce-millis-method-sig1"></a>
# `MiCrypto.generateNonce(millis:)`

**签名：** `public static func generateNonce(millis: Int64) -> String`<br>
**源码：** [MiCrypto.swift:81–90](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L81-L90)

**职责：** 生成 12-byte nonce 并 Base64。
**结果：** 前 8 byte 随机；millis/60000 转 UInt32；后 4 byte 大端写分钟值；调用 b64Encode。
**状态 / 副作用：** 随机数生成。
**边界：** 分钟数按 UInt32 截断；输入单位毫秒；固定 12 bytes。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["前 8 byte 随机"]
    N1["millis/60000 转 UInt32"]
    N2["后 4 byte 大端写分钟值"]
    N3["调用 b64Encode"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](../../../../Account/XiaomiClient/XiaomiClient/callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[MiCrypto.b64Encode(_:)](b64encode.md#sym-micrypto-micrypto-b64encode-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.callApi(region:path:dataJson:)"]
    N0 --> THIS
    N1["MiCrypto.b64Encode(_:)"]
    THIS --> N1
    THIS["MiCrypto.generateNonce(millis:)"]
```

**测试：** [testNonceShape · MiCryptoTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift)
