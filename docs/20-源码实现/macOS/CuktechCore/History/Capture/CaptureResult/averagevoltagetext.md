<a id="sym-capture-captureresult-averagevoltagetext-getter-sig1"></a>
# `CaptureResult.averageVoltageText`

**签名：** `public var averageVoltageText: String { get }`<br>
**源码：** [Capture.swift:427–429](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L427-L429)

**职责：** 格式化平均电压。
**结果：** >0.05 V 输出两位小数，否则“—”。
**状态 / 副作用：** 字符串分配。
**边界：** 单位 V。
