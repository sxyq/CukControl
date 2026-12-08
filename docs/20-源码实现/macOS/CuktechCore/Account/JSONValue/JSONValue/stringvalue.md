<a id="sym-jsonvalue-jsonvalue-stringvalue-getter-sig1"></a>
# `JSONValue.stringValue`

**签名：** `public var stringValue: String? { get }`<br>
**源码：** [JSONValue.swift:30–33](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L30-L33)

**职责：** 提取 string 关联值。
**结果：** 仅 .string 返回值，否则 nil。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
