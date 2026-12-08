<a id="sym-jsonvalue-jsonvalue-parseornil-method-sig1"></a>
# `JSONValue.parseOrNil(_:)`

**签名：** `public static func parseOrNil(_ text: String) -> JSONValue?`<br>
**源码：** [JSONValue.swift:168–170](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L168-L170)

**职责：** 提供非抛错解析入口。
**结果：** 调用 parse，以 try? 把错误转 nil。
**状态 / 副作用：** 成功 JSONValue，失败 nil，不保留错误类别。

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](../../XiaomiClient/XiaomiClient/callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 调用者：[XiaomiClient.parseFlatJson(_:)](../../XiaomiClient/XiaomiClient/parseflatjson.md#sym-xiaomiclient-xiaomiclient-parseflatjson-method-sig1)
- 被调者：[JSONValue.parse(_:)](parse.md#sym-jsonvalue-jsonvalue-parse-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.callApi(region:path:dataJson:)"]
    N0 --> THIS
    N1["XiaomiClient.parseFlatJson(_:)"]
    N1 --> THIS
    N2["JSONValue.parse(_:)"]
    THIS --> N2
    THIS["JSONValue.parseOrNil(_:)"]
```
