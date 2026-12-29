<a id="sym-panelview-panelmodel-flushcapturewrites-method-sig1"></a>
# `PanelModel.flushCaptureWrites()`

**签名：** `func flushCaptureWrites()`<br>
**源码：** [PanelView.swift:127–127](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L127-L127)

**职责：** 等待此前串行归档写任务完成。

**流程：** 转发至 `CaptureArchiveStore.flush()`，等待其串行队列中此前提交的归档工作结束。
**并发：** 调用线程阻塞至归档队列屏障完成。

**相关实现：** [TelemetryStore](../../../Capture/TelemetryStore/README.md)（历史实现 [CaptureArchiveStore](../../../../../../90-历史归档/源码实现/CaptureArchiveStore/README.md)）。
