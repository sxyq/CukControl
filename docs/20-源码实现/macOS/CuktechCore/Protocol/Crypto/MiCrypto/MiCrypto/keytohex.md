<a id="sym-micrypto-micrypto-keytohex-method-sig1"></a>
# `MiCrypto.keyToHex(_:)`

**签名：** `public static func keyToHex(_ key: String?) -> String?`<br>
**源码：** [MiCrypto.swift:168–175](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L168-L175)

**职责：** 把 24 位 hex 或 Base64 key 规范成小写 hex。
**结果：** trim；若长度 24 且全为 hex 则 lowercased；否则 Base64 解码，要求非空并转 hex。
**状态 / 副作用：** 临时字符串/字节。
**边界：** 空/无效/空解码 nil；24 字符只验证长度与 hex 字符。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["trim"]
    N1["若长度 24 且全为 hex 则 lowercased"]
    N2["否则 Base64 解码，要求非空并转 hex"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [if-raw-count-24-raw-allsatisfy](keytohex/closures/if-raw-count-24-raw-allsatisfy.md#sym-micrypto-micrypto-keytohex-closure-if-raw-count-24-raw-allsatisfy-closure-sig1)

## 相关实现
- 调用者：[XiaomiClient.buildDevice(_:region:)](../../../../Account/XiaomiClient/XiaomiClient/builddevice-region.md#sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1)
- 调用者：[XiaomiClient.parseFields(_:)](../../../../Account/XiaomiClient/XiaomiClient/parsefields.md#sym-xiaomiclient-xiaomiclient-parsefields-method-sig1)
- 被调者：[MiCrypto.b64Decode(_:)](b64decode.md#sym-micrypto-micrypto-b64decode-method-sig1)
- 被调者：[MiCrypto.keyToHex(_:).closure@if-raw-count-24-raw-allsatisfy](keytohex/closures/if-raw-count-24-raw-allsatisfy.md#sym-micrypto-micrypto-keytohex-closure-if-raw-count-24-raw-allsatisfy-closure-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.buildDevice(_:region:)"]
    N0 --> THIS
    N1["XiaomiClient.parseFields(_:)"]
    N1 --> THIS
    N2["MiCrypto.b64Decode(_:)"]
    THIS --> N2
    THIS["MiCrypto.keyToHex(_:)"]
```

**测试：** [testKeyToHex · MiCryptoTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/MiCryptoTests.swift)
