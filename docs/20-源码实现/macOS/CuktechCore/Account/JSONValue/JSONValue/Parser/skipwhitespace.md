<a id="sym-jsonvalue-jsonvalue-parser-skipwhitespace-method-sig1"></a>
# `JSONValue.Parser.skipWhitespace()`

**签名：** `mutating func skipWhitespace()`<br>
**源码：** [JSONValue.swift:178–183](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L178-L183)

**职责：** 跳过 JSON 空白。

**流程：** 仅当 byte 是空格/TAB/LF/CR 时递增 i。
**状态 / 副作用：** 原地改变局部 Parser 游标。

## 相关实现
- 调用者：[JSONValue.Parser.parseArray()](parsearray.md#sym-jsonvalue-jsonvalue-parser-parsearray-method-sig1)
- 调用者：[JSONValue.Parser.parseObject()](parseobject.md#sym-jsonvalue-jsonvalue-parser-parseobject-method-sig1)
- 调用者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)

```mermaid
flowchart LR
    N0["Parser.parseArray()"]
    N0 --> THIS
    N1["Parser.parseObject()"]
    N1 --> THIS
    N2["Parser.parseValue()"]
    N2 --> THIS
    THIS["Parser.skipWhitespace()"]
```
