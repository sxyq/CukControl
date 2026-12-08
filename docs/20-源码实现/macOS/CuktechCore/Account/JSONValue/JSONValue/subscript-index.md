<a id="sym-jsonvalue-jsonvalue-subscript-index-getter-sig1"></a>
# `JSONValue.subscript(index:)`

**签名：** `public subscript(index: Int) -> JSONValue? { get }`<br>
**源码：** [JSONValue.swift:88–91](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L88-L91)

**职责：** 通过整数下标读取 JSON 数组元素。
**结果：** `JSONValue?`；仅 `self` 为 `.array` 且 `index` 属于数组索引范围时返回元素，否则为 `nil`；不抛错。

**流程：** 检查枚举分支及 `a.indices.contains(index)`；通过后读取 `a[index]`。
**状态 / 副作用：** 只读数组，不修改 JSONValue。
**边界：** 非数组、负数及越界下标均返回 `nil`。

**测试：** [testJSONValueParseAndSerialize · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
