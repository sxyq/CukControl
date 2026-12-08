<a id="sym-capture-captureresult-reportcandidates-port-selected-within-method-sig1"></a>
# `CaptureResult.reportCandidates(_:port:selected:within:)`

**签名：** `public static func reportCandidates(_ records: [CaptureResult], port: Int, selected: CaptureResult, within window: ClosedRange<Date>) -> [CaptureResult]`<br>
**源码：** [Capture.swift:376–392](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L376-L392)

**职责：** 筛同设备、端口、日期窗重叠记录。
**结果：** selected.id 放优先数组；其余存记录与 ID；剩余按开始升序、ID 升序；优先项置前返回。
**状态 / 副作用：** 临时数组分配。
**边界：** 窗口边界包含；O(n+k log k)。

```mermaid
flowchart TD
    N0["selected.id 放优先数组"]
    N1["其余存记录与 ID"]
    N2["剩余按开始升序、ID 升序"]
    N3["优先项置前返回"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [remaining-sort](reportcandidates-port-selected-within/closures/remaining-sort.md#sym-capture-captureresult-reportcandidates-port-selected-within-closure-remaining-sort-closure-sig1)

## 相关实现
- 调用者：[CaptureReportPort.build(port:selectedRecord:records:window:)](../../CaptureReport/CaptureReportPort/build-port-selectedrecord-records-window.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1)
- 被调者：[CaptureResult.reportCandidates(_:port:selected:within:).closure@remaining-sort](reportcandidates-port-selected-within/closures/remaining-sort.md#sym-capture-captureresult-reportcandidates-port-selected-within-closure-remaining-sort-closure-sig1)
