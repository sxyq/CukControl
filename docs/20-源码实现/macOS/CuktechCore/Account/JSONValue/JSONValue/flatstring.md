<a id="sym-jsonvalue-jsonvalue-flatstring-method-sig1"></a>
# `JSONValue.flatString()`

**签名：** `public func flatString() -> String`<br>
**源码：** [JSONValue.swift:20–28](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L20-L28)

**职责：** 把值转换成云字段文本。
**结果：** 按 case 输出字符串、原数字、布尔或空串；数组/对象递归 rawText。
**状态 / 副作用：** 复合值生成 JSON；空串不区分 null 与空串。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

## 相关实现
- 被调者：[JSONValue.rawText()](rawtext.md#sym-jsonvalue-jsonvalue-rawtext-method-sig1)

**测试：** [testJSONValueParseAndSerialize · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
