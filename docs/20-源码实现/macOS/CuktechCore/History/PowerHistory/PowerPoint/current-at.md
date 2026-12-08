<a id="sym-powerhistory-powerpoint-current-at-method-sig1"></a>
# `PowerPoint.current(at:)`

**签名：** `public func current(at index: Int) -> Double`<br>
**源码：** [PowerHistory.swift:32–32](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L32-L32)

**职责：** 读取样本电流或缺测哨值。
**结果：** sample(at:) 后取 current，否则 -1。
**边界：** 单位 A。

## 相关实现
- 被调者：[PowerPoint.sample(at:)](sample-at.md#sym-powerhistory-powerpoint-sample-at-method-sig1)
