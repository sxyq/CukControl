<a id="sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1"></a>
# `CaptureReportPort.build(port:selectedRecord:records:window:)`

**签名：** `public static func build(port: Int, selectedRecord: CaptureResult, records: [CaptureResult], window: ClosedRange<Date>) -> Self`<br>
**源码：** [CaptureReport.swift:140–222](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L140-L222)

**职责：** 合并同设备同端口的历史记录为窗口报告曲线。
**结果：** 包含 pieces、points、maxima 的报告对象。；CSV 返回语义：Self
**状态 / 副作用：** 分配片段/点数组与集合；不改 records。
**边界：** 处理窗口裁切、缺测、重叠、重复时间与共享乘客。
**并发：** 同步计算，由调用方执行；无 Actor。

```mermaid
flowchart TD
    N0["筛候选"]
    N1["扣除重叠区间"]
    N2["排序片段"]
    N3["遍历 samples 裁切并积分 Wh/mAh"]
    N4["构造内部/边界点并去重时间"]
    N5["累计基线、gap segment 与观测秒"]
    N6["排序点并求 maxima"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
[简单闭包锚点](build-port-selectedrecord-records-window/closures.md)

## 相关实现
- 调用者：[CapturePortReportView.init(selectedRecord:records:exportDirectory:)](../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/init-selectedrecord-records-exportdirectory.md#sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-initializer-sig1)
- 调用者：[CapturePortReportView.init(selectedRecord:records:exportDirectory:).closure@ports-1-4-map](../../../../CuktechTray/Capture/CaptureTraceView/CapturePortReportView/init-selectedrecord-records-exportdirectory/closures.md#sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-closure-ports-1-4-map-closure-sig1)
- 被调者：[CaptureResult.reportCandidates(_:port:selected:within:)](../../Capture/CaptureResult/reportcandidates-port-selected-within.md#sym-capture-captureresult-reportcandidates-port-selected-within-method-sig1)
- 被调者：[CaptureReportMetric.maxima(for:)](../CaptureReportMetric/maxima-for.md#sym-capturereport-capturereportmetric-maxima-for-method-sig1)
- 被调者：[CaptureReportPort.build(port:selectedRecord:records:window:).closure@pieces-sort](build-port-selectedrecord-records-window/closures.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-closure-pieces-sort-closure-sig1)
- 被调者：[CaptureReportPort.build(port:selectedRecord:records:window:).closure@points-sort](build-port-selectedrecord-records-window/closures.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-closure-points-sort-closure-sig1)
- 被调者：[CaptureReportPort.totals(in:)](totals-in.md#sym-capturereport-capturereportport-totals-in-method-sig1)
- 被调者：[CaptureReportPort.uncovered(_:by:)](uncovered-by.md#sym-capturereport-capturereportport-uncovered-by-method-sig1)

```mermaid
flowchart LR
    N0["CapturePortReportView.init(selectedRecord:records:exportDirectory:)"]
    N0 --> THIS
    N1["CaptureResult.reportCandidates(_:port:selected:within:)"]
    THIS --> N1
    N2["CaptureReportMetric.maxima(for:)"]
    THIS --> N2
    N3["CaptureReportPort.totals(in:)"]
    THIS --> N3
    N4["CaptureReportPort.uncovered(_:by:)"]
    THIS --> N4
    THIS["CaptureReportPort.build(port:selectedRecord:records:window:)"]
```
