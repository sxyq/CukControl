<a id="sym-capture-captureresult-peakvoltagetext-getter-sig1"></a>
# `CaptureResult.peakVoltageText`

**签名：** `public var peakVoltageText: String { get }`<br>
**源码：** [Capture.swift:431–434](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L431-L434)

**职责：** 格式化最大电压。
**结果：** maxVoltage nil 为“—”，否则两位小数。
**状态 / 副作用：** 字符串分配。
**边界：** 原值单位 V。
