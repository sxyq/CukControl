<a id="sym-powerhistory-powerhistory-statistics-port-in-maximumgap-method-sig1"></a>
# `PowerHistory.statistics(port:in:maximumGap:)`

**签名：** `public func statistics(port: Int, in range: ClosedRange<Double>? = nil, maximumGap: Double = .infinity) -> CaptureStatistics`<br>
**源码：** [PowerHistory.swift:151–154](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L151-L154)

**职责：** 计算单口统计量。
**结果：** portSamples 后构造 CaptureStatistics。
**状态 / 副作用：** 分配统计结果。
**边界：** 非法端口通过缺样本处理。

## 相关实现
- 被调者：[PowerHistory.portSamples(_:)](portsamples.md#sym-powerhistory-powerhistory-portsamples-method-sig1)
