<a id="sym-capture-captureaccumulator-averagecurrent-getter-sig1"></a>
# `CaptureAccumulator.averageCurrent`

**签名：** `public var averageCurrent: Double { get }`<br>
**源码：** [Capture.swift:262–265](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L262-L265)

**职责：** 按有效秒数算平均电流。
**结果：** 无正时长或 A·s 返回 0；否则 ampSeconds/effectiveSeconds。
**边界：** 单位 A；O(1)。
