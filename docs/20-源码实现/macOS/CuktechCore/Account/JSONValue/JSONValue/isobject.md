<a id="sym-jsonvalue-jsonvalue-isobject-getter-sig1"></a>
# `JSONValue.isObject`

**签名：** `public var isObject: Bool { get }`<br>
**源码：** [JSONValue.swift:93–93](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L93-L93)

**职责：** 判断当前值是否为 `.object` 分支。
**结果：** `Bool`；为 `.object` 时返回 true，否则返回 false；不抛错。

**流程：** 读取 `objectValue`，非 nil 时返回 true。
**状态 / 副作用：** 无额外副作用。
**边界：** 枚举分支不匹配时返回 false。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。
