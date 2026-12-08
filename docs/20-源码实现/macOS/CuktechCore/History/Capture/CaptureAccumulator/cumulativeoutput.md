<a id="sym-capture-captureaccumulator-cumulativeoutput-method-sig1"></a>
# `CaptureAccumulator.cumulativeOutput()`

**签名：** `public func cumulativeOutput() -> [CaptureOutputPoint]`<br>
**源码：** [Capture.swift:244–246](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L244-L246)

**职责：** 生成原始采样累计 Wh/mAh 曲线。
**结果：** 调用 accumulating，maximumGap=1.5。
**状态 / 副作用：** 分配点数组。
**边界：** 不重采样/舍入；O(n)。

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
