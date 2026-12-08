<a id="sym-xiaomiclient-xiaomiclient-parsettl-method-sig1"></a>
# `XiaomiClient.parseTTL(_:)`

**签名：** `static func parseTTL(_ raw: String?) -> TimeInterval`<br>
**源码：** [XiaomiClient.swift:232–239](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L232-L239)

**职责：** 归一化 timeout 秒数。
**结果：** 默认 300；正数解析；大于 1000 当毫秒；夹到 30…300。
**边界：** 无效值回默认；O(1)。

```mermaid
flowchart TD
    N0["默认 300"]
    N1["正数解析"]
    N2["大于 1000 当毫秒"]
    N3["夹到 30…300"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[XiaomiClient.requestQr()](requestqr.md#sym-xiaomiclient-xiaomiclient-requestqr-method-sig1)

**测试：** [testParseTTL · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
