<a id="sym-panelview-panelmodel-savecaptures-method-sig1"></a>
# `PanelModel.saveCaptures(_:)`

**签名：** `func saveCaptures(_ records: [CaptureResult])`<br>
**源码：** [PanelView.swift:95–108](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L95-L108)

**职责：** 委托 `CaptureArchiveStore` 保存采集记录，并将成功结果合并到归档摘要列表。
**状态 / 副作用：** 更新 `archiveSummaries` 与 `archiveError`；记录文件由 `CaptureArchiveStore` 写入。
**并发：** 存档工作在 `CaptureArchiveStore` 的串行队列；完成回调更新模型状态。

**相关实现：** [TelemetryStore](../../../Capture/TelemetryStore/README.md)（历史实现 [CaptureArchiveStore](../../../../../../90-历史归档/源码实现/CaptureArchiveStore/README.md)）。

**需求：** [R-11](../../../../../../10-需求/产品需求索引.md)
