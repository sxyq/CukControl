<a id="sym-jsonvalue-jsonvalue-subscript-key-getter-sig1"></a>
# `JSONValue.subscript(key:)`

**签名：** `public subscript(key: String) -> JSONValue? { get }`<br>
**源码：** [JSONValue.swift:82–85](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L82-L85)

**职责：** 通过字符串键读取 JSON 对象字段。
**结果：** `JSONValue?`；仅 `self` 为 `.object` 且含该键时返回值，否则为 `nil`；不抛错。

**流程：** 对 `.object` 取出字典并按 `key` 查找；其他枚举分支直接返回 `nil`。
**状态 / 副作用：** 只读字典，不修改 JSONValue。
**边界：** 非对象与缺失键均返回 `nil`。
