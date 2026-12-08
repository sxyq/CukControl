<a id="sym-capture-captureresult-totalseconds-getter-sig1"></a>
# `CaptureResult.totalSeconds`

**签名：** `public var totalSeconds: Double { get }`<br>
**源码：** [Capture.swift:419–419](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L419-L419)

**职责：** 计算端到端采集秒数。
**结果：** endedAt.timeIntervalSince(startedAt)。
**边界：** 单位秒；不裁剪负值。
