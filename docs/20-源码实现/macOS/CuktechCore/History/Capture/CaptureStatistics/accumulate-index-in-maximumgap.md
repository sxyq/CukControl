<a id="sym-capture-capturestatistics-accumulate-index-in-maximumgap-method-sig1"></a>
# `CaptureStatistics.accumulate(_:index:in:maximumGap:)`

**签名：** `private mutating func accumulate(_ samples: [CaptureSample], index: Int, in range: ClosedRange<Double>, maximumGap: Double)`<br>
**源码：** [Capture.swift:140–149](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L140-L149)

**职责：** 把一段有效相邻样本积分加入统计。
**状态 / 副作用：** mutating 统计字段。
**边界：** 积分无效直接返回；index 必须指向非首样本。

```mermaid
flowchart TD
    N0["调用 integral"]
    N1["累加 observed 秒、Wh、A·s/3.6"]
    N2["当前 live 时累加 effectiveSeconds"]
    N3["更新共享标记"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[CaptureStatistics.init(samples:in:maximumGap:)](init-samples-in-maximumgap.md#sym-capture-capturestatistics-init-samples-in-maximumgap-initializer-sig1)
