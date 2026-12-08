<a id="sym-xiaomiclient-xiaomiclient-escape-method-sig1"></a>
# `XiaomiClient.escape(_:)`

**签名：** `static func escape(_ value: String) -> String`<br>
**源码：** [XiaomiClient.swift:189–192](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L189-L192)

**职责：** 百分号编码查询值。
**结果：** 调用 addingPercentEncoding，失败时原样返回。
**边界：** 失败回原值；O(n)。

## 相关实现
- 调用者：[XiaomiClient.buildQrRequestURL(millis:)](buildqrrequesturl-millis.md#sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-method-sig1)
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.buildQrRequestURL(millis:)"]
    N0 --> THIS
    N1["XiaomiClient.callApi(region:path:dataJson:)"]
    N1 --> THIS
    THIS["XiaomiClient.escape(_:)"]
```

**测试：** [testEscapeMatchesUriEscapeDataString · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
