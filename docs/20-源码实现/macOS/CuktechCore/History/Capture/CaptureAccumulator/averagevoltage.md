<a id="sym-capture-captureaccumulator-averagevoltage-getter-sig1"></a>
# `CaptureAccumulator.averageVoltage`

**签名：** `public var averageVoltage: Double { get }`<br>
**源码：** [Capture.swift:257–260](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L257-L260)

**职责：** 按有效秒数算平均电压。
**结果：** 无正时长或 V·s 返回 0；否则 voltSeconds/effectiveSeconds。
**边界：** 单位 V；O(1)。
