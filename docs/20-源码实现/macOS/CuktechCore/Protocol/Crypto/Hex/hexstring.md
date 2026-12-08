<a id="sym-hex-array-where-element-uint8-hexstring-getter-sig1"></a>
# `Array where Element == UInt8.hexString`

**签名：** `public var hexString: String { get }`<br>
**源码：** [Hex.swift:18–23](../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/Hex.swift#L18-L23)

**职责：** 把字节数组格式化成小写双位 hex。
**结果：** String；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 按数组顺序格式化 `%02x` 并拼接。
**状态 / 副作用：** 分配结果字符串。
**边界：** 空数组为空串。
