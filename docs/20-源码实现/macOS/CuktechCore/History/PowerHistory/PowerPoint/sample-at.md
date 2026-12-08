<a id="sym-powerhistory-powerpoint-sample-at-method-sig1"></a>
# `PowerPoint.sample(at:)`

**签名：** `public func sample(at index: Int) -> CaptureSample?`<br>
**源码：** [PowerHistory.swift:27–29](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L27-L29)

**职责：** 安全读取原始样本。
**结果：** 索引在 samples.indices 内才返回。
**边界：** 越界 nil。

## 相关实现
- 调用者：[PowerPoint.current(at:)](current-at.md#sym-powerhistory-powerpoint-current-at-method-sig1)
- 调用者：[PowerPoint.hasMeasuredInterval(at:since:)](hasmeasuredinterval-at-since.md#sym-powerhistory-powerpoint-hasmeasuredinterval-at-since-method-sig1)
- 调用者：[PowerPoint.voltage(at:)](voltage-at.md#sym-powerhistory-powerpoint-voltage-at-method-sig1)

```mermaid
flowchart LR
    N0["PowerPoint.current(at:)"]
    N0 --> THIS
    N1["PowerPoint.hasMeasuredInterval(at:since:)"]
    N1 --> THIS
    N2["PowerPoint.voltage(at:)"]
    N2 --> THIS
    THIS["PowerPoint.sample(at:)"]
```
