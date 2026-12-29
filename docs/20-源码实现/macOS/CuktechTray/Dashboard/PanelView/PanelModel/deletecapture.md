<a id="sym-panelview-panelmodel-deletecapture-method-sig1"></a>
# `PanelModel.deleteCapture(_:)`

**签名：** `func deleteCapture(_ summaries: [CaptureArchiveSummary])`<br>
**源码：** [PanelView.swift:114–125](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L114-L125)

**职责：** 委托 `CaptureArchiveStore` 删除所选归档组，并在成功后移除对应摘要。
**状态 / 副作用：** 删除由归档存储执行；更新 `archiveSummaries` 与 `archiveError`。
**并发：** 文件操作在 `CaptureArchiveStore` 的串行队列；完成回调更新模型状态。

**相关实现：** [TelemetryStore](../../../Capture/TelemetryStore/README.md)（历史实现 [CaptureArchiveStore](../../../../../../90-历史归档/源码实现/CaptureArchiveStore/README.md)）。

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
