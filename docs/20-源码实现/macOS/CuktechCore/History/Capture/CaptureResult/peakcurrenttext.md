<a id="sym-capture-captureresult-peakcurrenttext-getter-sig1"></a>
# `CaptureResult.peakCurrentText`

**签名：** `public var peakCurrentText: String { get }`<br>
**源码：** [Capture.swift:436–438](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L436-L438)

**职责：** 格式化最大电流。
**结果：** >0.005 A 输出两位小数，否则“—”。
**状态 / 副作用：** 字符串分配。
**边界：** 单位 A。
