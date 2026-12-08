<a id="sym-jsonvalue-jsonvalue-parser-parsearray-method-sig1"></a>
# `JSONValue.Parser.parseArray()`

**签名：** `mutating func parseArray() throws -> JSONValue`<br>
**源码：** [JSONValue.swift:233–246](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L233-L246)

**职责：** 解析数组元素。
**结果：** 消费 `[`；支持空数组；循环 parseValue 并 append，逗号续读，`]` 结束。
**状态 / 副作用：** 返回 array；子解析错误传播。

```mermaid
flowchart TD
    N0["消费 `[`"]
    N1["支持空数组"]
    N2["循环 parseValue 并 append，逗号续读，`]` 结束"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
- 被调者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
- 被调者：[JSONValue.Parser.skipWhitespace()](skipwhitespace.md#sym-jsonvalue-jsonvalue-parser-skipwhitespace-method-sig1)

```mermaid
flowchart LR
    N0["Parser.parseValue()"]
    N0 --> THIS
    N1["Parser.parseValue()"]
    THIS --> N1
    N2["Parser.skipWhitespace()"]
    THIS --> N2
    THIS["Parser.parseArray()"]
```

**测试：** [testJSONValueParseAndSerialize · XiaomiClientTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
