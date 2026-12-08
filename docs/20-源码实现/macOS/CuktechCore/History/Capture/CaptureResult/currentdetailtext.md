<a id="sym-capture-captureresult-currentdetailtext-getter-sig1"></a>
# `CaptureResult.currentDetailText`

**签名：** `public var currentDetailText: String { get }`<br>
**源码：** [Capture.swift:455–458](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L455-L458)

**职责：** 格式化平均/最大电流。
**结果：** peakCurrent≤0.005 A 返回“—”；否则输出两位小数。
**状态 / 副作用：** 字符串分配。
**边界：** 单位 A。
