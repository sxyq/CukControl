<a id="sym-capture-capturestatistics-averagepower-getter-sig1"></a>
# `CaptureStatistics.averagePower`

**签名：** `public var averagePower: Double { get }`<br>
**源码：** [Capture.swift:80–80](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L80-L80)

**职责：** 按带载时间折算平均瓦数。
**结果：** 有效时长正数时 Wh*3600/seconds，否则 0。
**边界：** 单位 W；O(1)。
