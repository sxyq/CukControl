<a id="sym-capture-captureresult-spansrails-getter-sig1"></a>
# `CaptureResult.spansRails`

**签名：** `public var spansRails: Bool { get }`<br>
**源码：** [Capture.swift:445–448](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L445-L448)

**职责：** 判断电压范围差是否至少 0.3 V。
**结果：** 要求 min/max 均存在，再比较绝对差。
**边界：** 缺任一范围 false。
