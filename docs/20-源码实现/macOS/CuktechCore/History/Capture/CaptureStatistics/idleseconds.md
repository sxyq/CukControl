<a id="sym-capture-capturestatistics-idleseconds-getter-sig1"></a>
# `CaptureStatistics.idleSeconds`

**签名：** `public var idleSeconds: Double { get }`<br>
**源码：** [Capture.swift:78–78](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L78-L78)

**职责：** 计算已观测但无效输出的秒数。
**结果：** max(0,observedSeconds-effectiveSeconds)。
**边界：** 不返回负值；O(1)。
