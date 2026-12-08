<a id="sym-capturereport-capturereportmetric-unit-getter-sig1"></a>
# `CaptureReportMetric.unit`

**签名：** `public var unit: String { get }`<br>
**源码：** [CaptureReport.swift:16–18](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L16-L18)

**职责：** 返回指标显示单位。
**结果：** W/V/A/Wh/mAh；不抛错。；CSV 返回语义：Void (implicit)

**流程：** switch 返回常量。
**边界：** 单位与 enum case 一一对应。
