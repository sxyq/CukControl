<a id="sym-capturereport-capturereportmetric-index-getter-sig1"></a>
# `CaptureReportMetric.index`

**签名：** `public var index: Int { get }`<br>
**源码：** [CaptureReport.swift:6–14](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L6-L14)

**职责：** 返回图表指标在投影数组中的 0-based 位置。
**结果：** 0…4 索引；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 按 case 固定映射。
**边界：** case 顺序对应 power/voltage/current/energy/charge。
