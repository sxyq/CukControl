<a id="sym-capture-captureoutputpoint-accumulating-samples-maximumgap-isordered-method-sig1"></a>
# `CaptureOutputPoint.accumulating(samples:maximumGap:isOrdered:)`

**签名：** `static func accumulating(samples: [CaptureSample], maximumGap: Double, isOrdered: inout Bool) -> [CaptureOutputPoint]`<br>
**源码：** [Capture.swift:165–180](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L165-L180)

**职责：** 遍历样本并累计 Wh/mAh。
**结果：** 检查时间顺序；相邻样本调 integral；累加能量/电量并追加点，记录是否有实测段。
**状态 / 副作用：** 写入 inout isOrdered。
**边界：** 倒序不排序；O(n)。

```mermaid
flowchart TD
    N0["检查时间顺序"]
    N1["相邻样本调 integral"]
    N2["累加能量/电量并追加点，记录是否有实测段"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[CaptureOutputPoint.accumulating(samples:maximumGap:)](accumulating-samples-maximumgap.md#sym-capture-captureoutputpoint-accumulating-samples-maximumgap-method-sig1)
