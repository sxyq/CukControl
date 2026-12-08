<a id="sym-capturereport-capturereportport-uncovered-by-method-sig1"></a>
# `CaptureReportPort.uncovered(_:by:)`

**签名：** `private static func uncovered(_ range: ClosedRange<Date>, by claimed: [ClosedRange<Date>]) -> [ClosedRange<Date>]`<br>
**源码：** [CaptureReport.swift:224–234](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L224-L234)

**职责：** 从目标日期区间扣除已占用片段。
**结果：** 未覆盖 ClosedRange<Date> 数组。；CSV 返回语义：[ClosedRange<Date>]
**状态 / 副作用：** 创建区间数组。
**边界：** <=/>= 端点按不相交处理，闭区间端点可相接。

```mermaid
flowchart TD
    N0["以 [range] 起始"]
    N1["依次减 occupied"]
    N2["不相交则保留，重叠则拆左右剩余区间"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [claimed-reduce-range](uncovered-by/closures/claimed-reduce-range.md#sym-capturereport-capturereportport-uncovered-by-closure-claimed-reduce-range-closure-sig1)

## 相关实现
- 调用者：[CaptureReportPort.build(port:selectedRecord:records:window:)](build-port-selectedrecord-records-window.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1)
- 被调者：[CaptureReportPort.uncovered(_:by:).closure@claimed-reduce-range](uncovered-by/closures/claimed-reduce-range.md#sym-capturereport-capturereportport-uncovered-by-closure-claimed-reduce-range-closure-sig1)
