<a id="sym-capture-captureresult-averagecurrenttext-getter-sig1"></a>
# `CaptureResult.averageCurrentText`

**签名：** `public var averageCurrentText: String { get }`<br>
**源码：** [Capture.swift:440–442](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L440-L442)

**职责：** 格式化平均电流。
**结果：** >0.005 A 输出两位小数，否则“—”。
**状态 / 副作用：** 字符串分配。
**边界：** 单位 A。
