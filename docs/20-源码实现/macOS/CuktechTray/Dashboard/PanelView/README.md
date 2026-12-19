# `PanelView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/PanelView.swift`

PanelModel 保存设备当前快照和轻量界面状态；曲线投影在 PowerChartView 消失时清除。PanelController 在 Popover 关闭后解除 NSPopover、HostingController 和状态按钮引用，下次打开重新创建内容视图。监测窗口和 Popover 分别维护可见状态，共用模型时只向可见面板发布快照。

`DashboardTransition` 将模式与预览进度传给 `DashboardSceneLayout`、`DeviceEntityView` 及各区内容。四个子视图始终保留，隐藏内容退出点击和辅助功能范围。`selectedPort` 仅选择详情，`chartVisiblePorts` 独立管理曲线端口。`PanelModel.chartAxisCache` 按 `LiveMetric` 分别保存纵轴状态，综合模式的三种物理单位不会互相替换缓存。

## DashboardSceneLayout

源码：[类型入口](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L410)。布局读取模式与预览进度；监测、模式、预览的端点分别为 `(0, 0)`、`(1, 0)`、`(0, 1)`。

- [dimensions(_:_:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L429) 计算响应式列宽与监测高度，模式高度取监测的 1.16 倍，预览在此基础上至少增加 36 pt。
- [sizeThatFits(proposal:subviews:cache:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L493) 按同一进度组合舞台、间距和曲线／模式卡片高度。
- [placeSubviews(in:proposal:subviews:cache:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L503) 放置实体、详情、曲线、模式卡片并连续插值中心位置。

## 类型
- [DeviceSelectionMenu](DeviceSelectionMenu/README.md)
- [Theme](Theme/README.md)
- [DashboardPresentation](DashboardPresentation/README.md)
- [PanelView](PanelView/README.md)
- [PanelController](PanelController/README.md)
- [PanelModel](PanelModel/README.md)
