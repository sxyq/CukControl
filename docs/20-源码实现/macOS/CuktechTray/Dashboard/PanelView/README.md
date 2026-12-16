# `PanelView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/PanelView.swift`

PanelModel 保存设备当前快照和轻量界面状态；曲线投影在 PowerChartView 消失时清除。PanelController 在 Popover 关闭后解除 NSPopover、HostingController 和状态按钮引用，下次打开重新创建内容视图。监测窗口和 Popover 分别维护可见状态，共用模型时只向可见面板发布快照。

## 类型
- [DeviceSelectionMenu](DeviceSelectionMenu/README.md)
- [Theme](Theme/README.md)
- [DashboardPresentation](DashboardPresentation/README.md)
- [PanelView](PanelView/README.md)
- [PanelController](PanelController/README.md)
- [PanelModel](PanelModel/README.md)
