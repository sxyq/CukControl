<a id="sym-capture-capturestatistics-missingseconds-getter-sig1"></a>
# `CaptureStatistics.missingSeconds`

**签名：** `public var missingSeconds: Double { get }`<br>
**源码：** [Capture.swift:77–77](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L77-L77)

**职责：** 计算总范围中未观测秒数。
**结果：** max(0,totalSeconds-observedSeconds)。
**边界：** 不返回负值；O(1)。
