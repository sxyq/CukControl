<a id="sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-initializer-sig1"></a>
# `CapturePortReportView.init(selectedRecord:records:exportDirectory:)`

**签名：** `init(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil)`<br>
**源码：** [CaptureTraceView.swift:290–309](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L290-L309)

**职责：** 从选定记录时窗建立四口报告模型与采样覆盖窗口
**结果：** 设置 window、retainedWindow、ports、hasTruncatedSamples；无错误；无抛出

**流程：** window=selectedRecord日期→遍历保留 samples 求最早/最晚绝对时刻并裁切→无时间跨度时退回 window→构建四端口→标记样本是否截断
**状态 / 副作用：** 遍历样本并创建四份报告模型
**边界：** window 是 selectedRecord.startedAt...endedAt；保留窗口夹在 window 内；仅 samples 代表曲线点

## 闭包
[简单闭包锚点](init-selectedrecord-records-exportdirectory/closures.md)

## 相关实现
- 被调者：[CaptureReportPort.build(port:selectedRecord:records:window:)](../../../../CuktechCore/History/CaptureReport/CaptureReportPort/build-port-selectedrecord-records-window.md#sym-capturereport-capturereportport-build-port-selectedrecord-records-window-method-sig1)
- 被调者：[CapturePortReportView.init(selectedRecord:records:exportDirectory:).closure@hastruncatedsamples-records-contains](init-selectedrecord-records-exportdirectory/closures.md#sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-closure-hastruncatedsamples-records-contains-closure-sig1)
- 被调者：[CapturePortReportView.init(selectedRecord:records:exportDirectory:).closure@ports-1-4-map](init-selectedrecord-records-exportdirectory/closures.md#sym-capturetraceview-captureportreportview-init-selectedrecord-records-exportdirectory-closure-ports-1-4-map-closure-sig1)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
