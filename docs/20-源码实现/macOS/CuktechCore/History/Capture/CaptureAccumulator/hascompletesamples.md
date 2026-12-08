<a id="sym-capture-captureaccumulator-hascompletesamples-getter-sig1"></a>
# `CaptureAccumulator.hasCompleteSamples`

**签名：** `public var hasCompleteSamples: Bool { get }`<br>
**源码：** [Capture.swift:222–222](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L222-L222)

**职责：** 比较已存点与总采样数。
**结果：** samples.count==sampleCount。
**边界：** 达到 7200 点上限后可能 false。
