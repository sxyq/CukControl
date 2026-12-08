<a id="sym-capture-captureaccumulator-averagepower-getter-sig1"></a>
# `CaptureAccumulator.averagePower`

**签名：** `public var averagePower: Double { get }`<br>
**源码：** [Capture.swift:250–253](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L250-L253)

**职责：** 按有效带载秒数算平均功率。
**结果：** 无正时长或能量返回 0；否则 Wh/(seconds/3600)。
**边界：** 单位 W；O(1)。
