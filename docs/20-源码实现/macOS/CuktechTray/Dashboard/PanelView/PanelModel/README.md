# `PanelModel`

源码：[PanelView.swift:14–309](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L14-L309)

## 状态与缓存

- 设备与界面状态：`device`、`devices`、`snapshot`、`busy`、`error`、`portFeedback`、`pinned`、`alwaysOnTop`。
- 面板可见性及刷新：`monitorVisible`、`popoverVisible`、`pollInterval`。
- 图表状态：`chartSeconds`、`chartVisiblePorts`、`chartMetric`、`chartSelectedRange`。
- 模型显示状态：`deviceViewpoint`、`devicePoseRequest`、`classicDeviceView`。
- 采集及归档状态：`capturePort`、`captureStats`、`captureStartedAt`、`archiveSummaries`、`archiveError`、`captureReportOrder`。
- 设备选择：`deviceAddress`。
- 私有缓存：`chartProjectionCache`、`outputSummaryCache`、按 `LiveMetric` 分开的 `chartAxisCache`。
- `captureStats` 仅在监测窗或弹出面板可见时通过 `objectWillChange` 通知界面。

## 主要入口

- `loadCaptureSummaries()`、`saveCaptures(_:)`、`loadCaptureGroup(_:completion:)`、`deleteCapture(_:)`、`flushCaptureWrites()`：通过 `CaptureArchiveStore` 管理归档；摘要和详情分别由 `CaptureArchiveReader.readSummaries(in:)`、`readGroup(_:in:)` 读取。
- `outputSummary(seconds:)`：按设备、历史修订、秒级窗口终点和当前总功率缓存输出摘要；共享计量排除重复端口。
- `chartProjection(metrics:ports:at:)`：复用当前 `PowerHistory` 的图表投影缓存。
- `chartAxis(for:metric:ports:)`：按指标分别缓存纵轴状态并稳定范围收缩。
- `clearChartProjection()`：清除投影、输出摘要及各指标纵轴缓存。
- `setDeviceViewpoint(_:animated:)`、`setClassicDeviceView(_:)`：更新模型视角或显示方式。
- `setPort(_:_:)`、`setScene(_:)`、`startCapture()`、`stopCapture()`：向 `TrayController` 提供的闭包转发操作。
- `loadCaptureSummaries()`、`logHistorySamplingSummary()` 的数据路径及其余成员位置见[函数技术说明索引](../../../../../../../docs/00-总览/数据表/函数技术说明索引.csv)。
