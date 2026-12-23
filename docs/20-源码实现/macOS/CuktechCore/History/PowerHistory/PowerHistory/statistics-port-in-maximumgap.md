<a id="sym-powerhistory-powerhistory-statistics-port-in-maximumgap-method-sig1"></a>
# `PowerHistory.statistics(port:in:maximumGap:)`

**签名：** `public func statistics(port: Int, in range: ClosedRange<Double>? = nil, maximumGap: Double? = nil) -> CaptureStatistics`<br>
**源码：** [PowerHistory.swift:165–171](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L165-L171)

**职责：** 计算单口统计量。
**结果：** portSamples 后构造 CaptureStatistics。
**状态 / 副作用：** 分配统计结果。
**边界：** 非法端口通过缺样本处理。

## 相关实现
- 被调者：[PowerHistory.portSamples(_:includingPrevious:)](portsamples-includingprevious.md#sym-powerhistory-powerhistory-portsamples-includingprevious-method-sig1)
