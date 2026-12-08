<a id="sym-powerhistory-powerpoint-at-method-sig1"></a>
# `PowerPoint.at(_:)`

**签名：** `public func at(_ index: Int) -> Double`<br>
**源码：** [PowerHistory.swift:23–25](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L23-L25)

**职责：** 安全读取瓦数。
**结果：** index 有效取值，否则 -1。
**边界：** 0…3 为四口索引；负瓦数作断点。
