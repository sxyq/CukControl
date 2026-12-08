<a id="sym-jsonvalue-jsonvalue-parser-parseobject-method-sig1"></a>
# `JSONValue.Parser.parseObject()`

**签名：** `mutating func parseObject() throws -> JSONValue`<br>
**源码：** [JSONValue.swift:210–231](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L210-L231)

**职责：** 解析对象成员。
**结果：** 消费 `{`；支持空对象；循环读取字符串 key、冒号和值并写入字典；逗号续读，`}` 结束。
**状态 / 副作用：** 返回 object；语法/截断报 ParseError。

```mermaid
flowchart TD
    N0["消费 `{`"]
    N1["支持空对象"]
    N2["循环读取字符串 key、冒号和值并写入字典"]
    N3["逗号续读，`}` 结束"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
- 被调者：[JSONValue.Parser.parseString()](parsestring.md#sym-jsonvalue-jsonvalue-parser-parsestring-method-sig1)
- 被调者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
- 被调者：[JSONValue.Parser.skipWhitespace()](skipwhitespace.md#sym-jsonvalue-jsonvalue-parser-skipwhitespace-method-sig1)

```mermaid
flowchart LR
    N0["Parser.parseValue()"]
    N0 --> THIS
    N1["Parser.parseString()"]
    THIS --> N1
    N2["Parser.parseValue()"]
    THIS --> N2
    N3["Parser.skipWhitespace()"]
    THIS --> N3
    THIS["Parser.parseObject()"]
```
