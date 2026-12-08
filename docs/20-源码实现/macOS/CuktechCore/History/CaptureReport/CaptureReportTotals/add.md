<a id="sym-capturereport-capturereporttotals-add-method-sig1"></a>
# `CaptureReportTotals.add(_:)`

**签名：** `mutating func add(_ value: Self)`<br>
**源码：** [CaptureReport.swift:73–82](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L73-L82)

**职责：** 将片段汇总加入报告总量。
**状态 / 副作用：** 修改 self。
**边界：** 输入字段需同单位/范围。

```mermaid
flowchart TD
    N0["逐项累加能量、电量、时长、样本数"]
    N1["peak 取 max"]
    N2["shared 标记 OR"]
    N0 --> N1
    N1 --> N2
```
