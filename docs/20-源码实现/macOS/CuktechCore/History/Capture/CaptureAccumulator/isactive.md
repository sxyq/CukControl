<a id="sym-capture-captureaccumulator-isactive-getter-sig1"></a>
# `CaptureAccumulator.isActive`

**签名：** `public var isActive: Bool { get }`<br>
**源码：** [Capture.swift:268–270](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L268-L270)

**职责：** 判断最近一次读数仍在输出。
**结果：** lastVoltage*lastCurrent>0.05 且 lastVoltage>0.05。
**边界：** 固定阈值；O(1)。
