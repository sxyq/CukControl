<a id="sym-capture-captureoutputpoint-accumulating-samples-maximumgap-method-sig1"></a>
# `CaptureOutputPoint.accumulating(samples:maximumGap:)`

**签名：** `static func accumulating(samples: [CaptureSample], maximumGap: Double) -> [CaptureOutputPoint]`<br>
**源码：** [Capture.swift:160–163](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L160-L163)

**职责：** 从样本生成累计输出点。
**结果：** 创建 isOrdered 并调用重载。
**边界：** 具体扫描规则见重载。

## 相关实现
- 被调者：[CaptureOutputPoint.accumulating(samples:maximumGap:isOrdered:)](accumulating-samples-maximumgap-isordered.md#sym-capture-captureoutputpoint-accumulating-samples-maximumgap-isordered-method-sig1)
