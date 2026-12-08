<a id="sym-powerhistory-powerhistory-portsamples-method-sig1"></a>
# `PowerHistory.portSamples(_:)`

**签名：** `private func portSamples(_ port: Int) -> [CaptureSample]`<br>
**源码：** [PowerHistory.swift:239–243](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L239-L243)

**职责：** 抽取某端口样本并保留缺测断点。
**结果：** 遍历 points[firstPoint...]；缺失则构造负值 live=false 样本。
**状态 / 副作用：** 分配数组。
**边界：** 缺测不补为 0；O(n)。

## 闭包
[简单闭包锚点](portsamples/closures.md)

## 相关实现
- 调用者：[PowerHistory.chartOutput(port:windowStart:maximumGap:)](chartoutput-port-windowstart-maximumgap.md#sym-powerhistory-powerhistory-chartoutput-port-windowstart-maximumgap-method-sig1)
- 调用者：[PowerHistory.cumulativeOutput(port:maximumGap:)](cumulativeoutput-port-maximumgap.md#sym-powerhistory-powerhistory-cumulativeoutput-port-maximumgap-method-sig1)
- 调用者：[PowerHistory.statistics(port:in:maximumGap:)](statistics-port-in-maximumgap.md#sym-powerhistory-powerhistory-statistics-port-in-maximumgap-method-sig1)
- 被调者：[PowerHistory.portSamples(_:).closure@points-firstpoint-map](portsamples/closures.md#sym-powerhistory-powerhistory-portsamples-closure-points-firstpoint-map-closure-sig1)

```mermaid
flowchart LR
    N0["PowerHistory.chartOutput(port:windowStart:maximumGap:)"]
    N0 --> THIS
    N1["PowerHistory.cumulativeOutput(port:maximumGap:)"]
    N1 --> THIS
    N2["PowerHistory.statistics(port:in:maximumGap:)"]
    N2 --> THIS
    THIS["PowerHistory.portSamples(_:)"]
```
