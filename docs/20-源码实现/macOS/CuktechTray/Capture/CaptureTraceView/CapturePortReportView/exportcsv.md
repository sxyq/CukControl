<a id="sym-capturetraceview-captureportreportview-exportcsv-method-sig1"></a>
# `CapturePortReportView.exportCSV()`

**签名：** `private func exportCSV()`<br>
**源码：** [CaptureTraceView.swift:494–526](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L494-L526)

**职责：** 导出所有输入记录的保留样本为四口 CSV

**流程：** 按 portIndex 排序→逐条调用 csvText→删表头/空行→加端口列→BOM 与 CRLF→目录或 NSSavePanel→atomic 写
**状态 / 副作用：** 创建目录（指定目录时）、显示面板、写文件、更新 @ViewState
**边界：** 不按时间 window/metric/selection 裁切，仅含保留点

## 闭包
[简单闭包锚点](exportcsv/closures.md)
- [for-record-in-records-sorted-by](exportcsv/closures/for-record-in-records-sorted-by.md#sym-capturetraceview-captureportreportview-exportcsv-closure-for-record-in-records-sorted-by-closure-sig1)

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[CapturePortReportView.exportCSV().closure@filter](exportcsv/closures.md#sym-capturetraceview-captureportreportview-exportcsv-closure-filter-closure-sig1)
- 被调者：[CapturePortReportView.exportCSV().closure@filter-0-isempty-map](exportcsv/closures.md#sym-capturetraceview-captureportreportview-exportcsv-closure-filter-0-isempty-map-closure-sig1)
- 被调者：[CapturePortReportView.exportCSV().closure@for-record-in-records-sorted-by](exportcsv/closures/for-record-in-records-sorted-by.md#sym-capturetraceview-captureportreportview-exportcsv-closure-for-record-in-records-sorted-by-closure-sig1)
