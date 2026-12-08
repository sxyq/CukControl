<a id="sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-method-sig1"></a>
# `XiaomiClient.buildQrRequestURL(millis:)`

**签名：** `public static func buildQrRequestURL(millis: Int64) -> String`<br>
**源码：** [XiaomiClient.swift:197–211](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L197-L211)

**职责：** 构造扫码 URL。
**结果：** 固定次序追加并编码二维码参数，含双重编码 qs 与毫秒时间戳。
**状态 / 副作用：** 修改局部 url。
**边界：** qs 编码形式固定；O(n)。

## 相关实现
- 调用者：[XiaomiClient.requestQr()](requestqr.md#sym-xiaomiclient-xiaomiclient-requestqr-method-sig1)
- 被调者：[XiaomiClient.escape(_:)](escape.md#sym-xiaomiclient-xiaomiclient-escape-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.requestQr()"]
    N0 --> THIS
    N1["XiaomiClient.escape(_:)"]
    THIS --> N1
    THIS["XiaomiClient.buildQrRequestURL(millis:)"]
```

**测试：** [testQRRequestURLHasDoubleEncodedQs · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
