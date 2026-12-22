# `PanelView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/PanelView.swift`

当前本地版本 0.3.1，对应功能提交 `27f81cc`，更新于 2026-12-20。PanelModel 保存设备当前快照和界面状态，窗口销毁时沿 `clearChartProjection` 清除曲线及概览缓存。PanelController 在 Popover 关闭后解除 NSPopover、HostingController 和状态按钮引用，下次打开重新创建内容视图。

`DashboardTransition` 由一个 `AnimatablePair` 生成三态 `DevicePresentationState`，统一驱动模型倍率、位置、端口、详情、曲线和模式卡片，快速反向延续当前呈现值。倍率为 1／1.22／1.38，三态进度非负且和为 1。`DashboardSceneMetrics` 将监测参考尺寸与最大场景画布分开，真实窗口尺寸改变时才更新画布。

`selectedPort` 仅选择详情，`chartVisiblePorts` 独立管理曲线端口，`chartAxisCache` 按 `LiveMetric` 分别保存纵轴。`outputSummary` 缓存按设备 ID、历史 `contentRevision` UUID、秒数、当前秒窗口终点和当前功率键控；共享计量关系随历史修订，当前计量变化由当前功率键反映。

## DashboardSceneLayout

源码：[类型入口](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L492)。布局读取三态进度，监测、模式、预览端点分别为 `(0, 0)`、`(1, 0)`、`(0, 1)`。

- [dimensions(_:_:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L505) 复用窗口级 metrics，插值上部布局高度。
- [sizeThatFits(proposal:subviews:cache:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L543) 按同一进度组合舞台、间距和曲线／模式卡片高度。
- [placeSubviews(in:proposal:subviews:cache:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L553) 保持 Metal 画布尺寸，连续移动布局中心，其他内容位于场景上层。

## 类型
- [DeviceSelectionMenu](DeviceSelectionMenu/README.md)
- [Theme](Theme/README.md)
- [DashboardPresentation](DashboardPresentation/README.md)
- [PanelView](PanelView/README.md)
- [PanelController](PanelController/README.md)
- [PanelModel](PanelModel/README.md)
