<a id="sym-capture-captureresult-measurementname-getter-sig1"></a>
# `CaptureResult.measurementName`

**签名：** `public var measurementName: String { get }`<br>
**源码：** [Capture.swift:463–463](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L463-L463)

**职责：** 选择报告测量名称。
**结果：** 含共享通道用 mergedPairName，否则 portName。
**边界：** 共享通道不能拆成单口值。
