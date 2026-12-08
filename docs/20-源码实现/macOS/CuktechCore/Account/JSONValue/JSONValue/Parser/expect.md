<a id="sym-jsonvalue-jsonvalue-parser-expect-method-sig1"></a>
# `JSONValue.Parser.expect(_:)`

**签名：** `mutating func expect(_ literal: String) throws`<br>
**源码：** [JSONValue.swift:200–208](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L200-L208)

**职责：** 验证字面量 UTF-8 字节。

**流程：** 逐 byte 比较并推进 i；耗尽 unexpectedEnd，不匹配 unexpectedCharacter。
**状态 / 副作用：** 无返回值；可抛 ParseError。

## 相关实现
- 调用者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
