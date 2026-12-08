<a id="sym-capture-capturestatistics-init-samples-in-maximumgap-initializer-sig1"></a>
# `CaptureStatistics.init(samples:in:maximumGap:)`

**签名：** `public init(samples: [CaptureSample], in range: ClosedRange<Double>? = nil, maximumGap: Double = CaptureAccumulator.maximumSampleGap)`<br>
**源码：** [Capture.swift:82–138](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L82-L138)

**职责：** 按时间范围累计样本数、峰值、实测区间、Wh 和 mAh。
**结果：** 扫描最早/最晚并判断顺序；选择显式或全范围；有序用二分定位区间和边界样本，无序全扫；对有效相邻段调用 accumulate。
**状态 / 副作用：** 初始化统计字段。
**边界：** 缺测/负值/共享段不插补；空样本范围为 0...0；O(n) 无序或 O(log n+k) 有序。

```mermaid
flowchart TD
    N0["扫描最早/最晚并判断顺序"]
    N1["选择显式或全范围"]
    N2["有序用二分定位区间和边界样本，无序全扫"]
    N3["对有效相邻段调用 accumulate"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[CaptureStatistics.accumulate(_:index:in:maximumGap:)](accumulate-index-in-maximumgap.md#sym-capture-capturestatistics-accumulate-index-in-maximumgap-method-sig1)
