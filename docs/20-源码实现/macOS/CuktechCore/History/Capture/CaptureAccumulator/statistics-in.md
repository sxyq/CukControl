<a id="sym-capture-captureaccumulator-statistics-in-method-sig1"></a>
# `CaptureAccumulator.statistics(in:)`

**签名：** `public func statistics(in range: ClosedRange<Double>? = nil) -> CaptureStatistics`<br>
**源码：** [Capture.swift:239–241](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L239-L241)

**职责：** 从保留样本重新生成 CaptureStatistics。
**结果：** 调用 CaptureStatistics(samples:in:)。
**状态 / 副作用：** 创建结果值。
**边界：** 只统计当前保留 samples。

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)

**测试：** [testSharedChannelOwnerAndPassengerSamplesAreIdentified · CaptureTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/CaptureTests.swift)
