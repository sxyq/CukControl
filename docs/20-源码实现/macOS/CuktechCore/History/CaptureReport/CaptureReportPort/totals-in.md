<a id="sym-capturereport-capturereportport-totals-in-method-sig1"></a>
# `CaptureReportPort.totals(in:)`

**签名：** `public func totals(in range: ClosedRange<Date>) -> CaptureReportTotals`<br>
**源码：** [CaptureReport.swift:134–138](../../../../../../../src/macos/Sources/CuktechCore/History/CaptureReport.swift#L134-L138)

**职责：** 合并端口所有片段在指定窗口中的统计。
**结果：** CaptureReportTotals；不抛错。；CSV 返回语义：CaptureReportTotals

**流程：** reduce(into:) 遍历 pieces；非 nil 片段 totals 合并到 result。
**状态 / 副作用：** 创建并修改局部汇总值。
**边界：** 无交集片段忽略。

## 闭包
- [pieces-reduce-into-capturereporttotals](totals-in/closures/pieces-reduce-into-capturereporttotals.md#sym-capturereport-capturereportport-totals-in-closure-pieces-reduce-into-capturereporttotals-closure-sig1)

## 相关实现
- 调用者：[CaptureReportPort.build(port:selectedRecord:records:window:)](build-port-selectedrecord-records-window.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1)
- 被调者：[CaptureReportPort.totals(in:).closure@pieces-reduce-into-capturereporttotals](totals-in/closures/pieces-reduce-into-capturereporttotals.md#sym-capturereport-capturereportport-totals-in-closure-pieces-reduce-into-capturereporttotals-closure-sig1)

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
