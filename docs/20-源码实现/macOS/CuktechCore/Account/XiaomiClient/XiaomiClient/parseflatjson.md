<a id="sym-xiaomiclient-xiaomiclient-parseflatjson-method-sig1"></a>
# `XiaomiClient.parseFlatJson(_:)`

**签名：** `static func parseFlatJson(_ text: String) -> [String: String]`<br>
**源码：** [XiaomiClient.swift:642–653](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L642-L653)

**职责：** 解析米家扁平 JSON 包装。
**结果：** 删 START/END、trim、parseOrNil、要求 object、逐值 flatString。
**状态 / 副作用：** 临时字典。
**边界：** 空/非法/非对象返回空。

## 相关实现
- 调用者：[XiaomiClient.requestQr()](requestqr.md#sym-xiaomiclient-xiaomiclient-requestqr-method-sig1)
- 调用者：[XiaomiClient.waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)
- 被调者：[JSONValue.parseOrNil(_:)](../../JSONValue/JSONValue/parseornil.md#sym-jsonvalue-jsonvalue-parseornil-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.requestQr()"]
    N0 --> THIS
    N1["XiaomiClient.waitForScan(_:)"]
    N1 --> THIS
    N2["JSONValue.parseOrNil(_:)"]
    THIS --> N2
    THIS["XiaomiClient.parseFlatJson(_:)"]
```
