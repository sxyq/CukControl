<a id="sym-jsonvalue-jsonvalue-objectvalue-getter-sig1"></a>
# `JSONValue.objectValue`

**签名：** `public var objectValue: [String: JSONValue]? { get }`<br>
**源码：** [JSONValue.swift:35–38](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L35-L38)

**职责：** 提取 object 字典。
**结果：** 仅 .object 返回字典，否则 nil。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
