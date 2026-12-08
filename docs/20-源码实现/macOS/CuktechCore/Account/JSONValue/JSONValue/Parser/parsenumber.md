<a id="sym-jsonvalue-jsonvalue-parser-parsenumber-method-sig1"></a>
# `JSONValue.Parser.parseNumber()`

**签名：** `mutating func parseNumber() throws -> String`<br>
**源码：** [JSONValue.swift:323–362](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L323-L362)

**职责：** 按 JSON number 文法读取原文本。
**结果：** 可选负号；解析整数；可选小数和指数且各自要求数字；切出原 byte 区间。
**状态 / 副作用：** 返回原始 String；非法数字报 unexpectedCharacter 或 unexpectedEnd。

```mermaid
flowchart TD
    N0["可选负号"]
    N1["解析整数"]
    N2["可选小数和指数且各自要求数字"]
    N3["切出原 byte 区间"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
