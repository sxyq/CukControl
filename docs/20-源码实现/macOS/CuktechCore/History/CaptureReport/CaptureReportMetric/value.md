<a id="sym-capturereport-capturereportmetric-value-method-sig1"></a>
# `CaptureReportMetric.value(_:)`

**签名：** `public func value(_ point: CaptureReportPoint) -> Double`<br>
**源码：** [CaptureReport.swift:20–29](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L20-L29)

**职责：** 读取报告点的指定指标值。
**结果：** W/V/A/Wh/mAh 对应 Double；共享乘客返回 -1。；CSV 返回语义：Double

**流程：** 先排除 sharedPassenger，再按 case 取 sample 或累计值。
**边界：** 共享乘客不绘制任何指标。

## 相关实现
- 调用者：[CaptureReportMetric.maxima(for:)](maxima-for.md#sym-capturereport-capturereportmetric-maxima-for-method-sig1)
