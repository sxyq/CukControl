<a id="sym-jsonvalue-jsonvalue-parser-parsehex4-method-sig1"></a>
# `JSONValue.Parser.parseHex4()`

**签名：** `mutating func parseHex4() throws -> UInt32`<br>
**源码：** [JSONValue.swift:305–321](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L305-L321)

**职责：** 读取四位十六进制转义值。
**结果：** 确认四 byte 存在，逐字节识别 0-9/a-f/A-F 并累积 UInt32。
**状态 / 副作用：** 长度不足 unexpectedEnd，非法字符 badEscape。

## 相关实现
- 调用者：[JSONValue.Parser.parseString()](parsestring.md#sym-jsonvalue-jsonvalue-parser-parsestring-method-sig1)

**测试：** [testJSONValueEscapes · XiaomiClientTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
