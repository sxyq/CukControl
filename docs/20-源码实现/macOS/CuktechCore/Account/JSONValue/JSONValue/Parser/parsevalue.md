<a id="sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1"></a>
# `JSONValue.Parser.parseValue()`

**签名：** `mutating func parseValue() throws -> JSONValue`<br>
**源码：** [JSONValue.swift:185–198](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L185-L198)

**职责：** 识别当前 JSON 值。
**结果：** 先跳空白，再按首 byte 分派 object/array/string/true/false/null，其他进入数字解析。
**状态 / 副作用：** 返回 JSONValue；子解析错误传播，输入耗尽 unexpectedEnd。

## 相关实现
- 调用者：[JSONValue.Parser.parseArray()](parsearray.md#sym-jsonvalue-jsonvalue-parser-parsearray-method-sig1)
- 调用者：[JSONValue.Parser.parseObject()](parseobject.md#sym-jsonvalue-jsonvalue-parser-parseobject-method-sig1)
- 被调者：[JSONValue.Parser.expect(_:)](expect.md#sym-jsonvalue-jsonvalue-parser-expect-method-sig1)
- 被调者：[JSONValue.Parser.parseArray()](parsearray.md#sym-jsonvalue-jsonvalue-parser-parsearray-method-sig1)
- 被调者：[JSONValue.Parser.parseNumber()](parsenumber.md#sym-jsonvalue-jsonvalue-parser-parsenumber-method-sig1)
- 被调者：[JSONValue.Parser.parseObject()](parseobject.md#sym-jsonvalue-jsonvalue-parser-parseobject-method-sig1)
- 被调者：[JSONValue.Parser.parseString()](parsestring.md#sym-jsonvalue-jsonvalue-parser-parsestring-method-sig1)
- 被调者：[JSONValue.Parser.skipWhitespace()](skipwhitespace.md#sym-jsonvalue-jsonvalue-parser-skipwhitespace-method-sig1)

```mermaid
flowchart LR
    N0["Parser.parseArray()"]
    N0 --> THIS
    N1["Parser.parseObject()"]
    N1 --> THIS
    N2["Parser.expect(_:)"]
    THIS --> N2
    N3["Parser.parseArray()"]
    THIS --> N3
    N4["Parser.parseNumber()"]
    THIS --> N4
    N5["Parser.parseObject()"]
    THIS --> N5
    N6["Parser.parseString()"]
    THIS --> N6
    N7["Parser.skipWhitespace()"]
    THIS --> N7
    THIS["Parser.parseValue()"]
```
