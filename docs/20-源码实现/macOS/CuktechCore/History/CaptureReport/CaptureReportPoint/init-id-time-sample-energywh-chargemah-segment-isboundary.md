<a id="sym-capturereport-capturereportpoint-init-id-time-sample-energywh-chargemah-segment-isboundary-initializer-sig1"></a>
# `CaptureReportPoint.init(id:time:sample:energyWh:chargeMAh:segment:isBoundary:)`

**签名：** `public init(id: String, time: Date, sample: CaptureSample, energyWh: Double, chargeMAh: Double, segment: String, isBoundary: Bool)`<br>
**源码：** [CaptureReport.swift:51–60](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L51-L60)

**职责：** 构造报告曲线点及边界标记。
**结果：** 字段逐项保存；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 逐字段赋值。
**状态 / 副作用：** 仅构造值。
**边界：** 不验证单位或时间。
