<a id="sym-powerhistory-powerpoint-voltage-at-method-sig1"></a>
# `PowerPoint.voltage(at:)`

**签名：** `public func voltage(at index: Int) -> Double`<br>
**源码：** [PowerHistory.swift:31–31](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L31-L31)

**职责：** 读取样本电压或缺测哨值。
**结果：** sample(at:) 后取 voltage，否则 -1。
**边界：** 单位 V。

## 相关实现
- 被调者：[PowerPoint.sample(at:)](sample-at.md#sym-powerhistory-powerpoint-sample-at-method-sig1)
