<a id="sym-capturereport-capturereportmetric-maxima-for-method-sig1"></a>
# `CaptureReportMetric.maxima(for:)`

**签名：** `public static func maxima(for points: [CaptureReportPoint]) -> [Double]`<br>
**源码：** [CaptureReport.swift:31–39](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L31-L39)

**职责：** 求五类图表指标各自最大值。
**结果：** 长度 allCases.count 的数组；空输入全 0。；CSV 返回语义：[Double]
**状态 / 副作用：** 分配结果数组。
**边界：** 空输入保持全零。

```mermaid
flowchart TD
    N0["创建零数组"]
    N1["遍历每个点及指标"]
    N2["更新对应最大值"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[CaptureReportPort.build(port:selectedRecord:records:window:)](../CaptureReportPort/build-port-selectedrecord-records-window.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1)
- 被调者：[CaptureReportMetric.value(_:)](value.md#sym-capturereport-capturereportmetric-value-method-sig1)

```mermaid
flowchart LR
    N0["CaptureReportPort.build(port:selectedRecord:records:window:)"]
    N0 --> THIS
    N1["CaptureReportMetric.value(_:)"]
    THIS --> N1
    THIS["CaptureReportMetric.maxima(for:)"]
```
