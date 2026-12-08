<a id="sym-jsonvalue-jsonvalue-parse-method-sig1"></a>
# `JSONValue.parse(_:)`

**签名：** `public static func parse(_ text: String) throws -> JSONValue`<br>
**源码：** [JSONValue.swift:157–165](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L157-L165)

**职责：** 解析完整 JSON 根值并拒绝尾随内容。
**结果：** 转为 UTF-8；解析一个值；跳 JSON 空白；若仍有字节抛 unexpectedCharacter。
**状态 / 副作用：** throws ParseError：unexpectedEnd/unexpectedCharacter/badEscape。

```mermaid
flowchart TD
    N0["转为 UTF-8"]
    N1["解析一个值"]
    N2["跳 JSON 空白"]
    N3["若仍有字节抛 unexpectedCharacter"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[JSONValue.parseOrNil(_:)](parseornil.md#sym-jsonvalue-jsonvalue-parseornil-method-sig1)
