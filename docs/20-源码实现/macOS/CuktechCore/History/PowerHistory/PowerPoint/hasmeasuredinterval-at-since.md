<a id="sym-powerhistory-powerpoint-hasmeasuredinterval-at-since-method-sig1"></a>
# `PowerPoint.hasMeasuredInterval(at:since:)`

**签名：** `public func hasMeasuredInterval(at index: Int, since previous: PowerPoint) -> Bool`<br>
**源码：** [PowerHistory.swift:35–38](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L35-L38)

**职责：** 判定两时刻样本可否积分。
**结果：** 两端样本存在后调用 integral(maximumGap: infinity)。
**边界：** 积分约束仍由 CaptureSample 执行。

## 相关实现
- 被调者：[PowerPoint.sample(at:)](sample-at.md#sym-powerhistory-powerpoint-sample-at-method-sig1)
