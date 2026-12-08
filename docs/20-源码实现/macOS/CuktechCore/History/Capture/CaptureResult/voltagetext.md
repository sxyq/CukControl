<a id="sym-capture-captureresult-voltagetext-getter-sig1"></a>
# `CaptureResult.voltageText`

**签名：** `public var voltageText: String { get }`<br>
**源码：** [Capture.swift:467–471](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L467-L471)

**职责：** 格式化电压区间。
**结果：** 无范围“—”；差<0.15 V 显示最高值，否则低–高。
**状态 / 副作用：** 字符串分配。
**边界：** 单位 V。
