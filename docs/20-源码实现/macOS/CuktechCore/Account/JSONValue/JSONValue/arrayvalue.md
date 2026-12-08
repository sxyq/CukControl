<a id="sym-jsonvalue-jsonvalue-arrayvalue-getter-sig1"></a>
# `JSONValue.arrayValue`

**签名：** `public var arrayValue: [JSONValue]? { get }`<br>
**源码：** [JSONValue.swift:40–43](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L40-L43)

**职责：** 提取 array 关联值。
**结果：** 仅 .array 返回数组，否则 nil。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
