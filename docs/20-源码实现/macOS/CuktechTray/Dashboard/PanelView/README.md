# `PanelView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/PanelView.swift`

PanelModel 保存设备当前快照和轻量界面状态；曲线投影在 PowerChartView 消失时清除。PanelController 在 Popover 关闭后解除 NSPopover、HostingController 和状态按钮引用，下次打开重新创建内容视图。监测窗口和 Popover 分别维护可见状态，共用模型时只向可见面板发布快照。

`DashboardSceneLayout` 以模式与预览的两个进度值插值设备尺寸、中心位置、详情位置及下方内容高度。四个子视图始终保留，隐藏内容退出点击和辅助功能范围；切换不会重新创建模型或曲线。`PanelView.focusedPort` 初值为 `nil`，端口卡片与曲线按钮共用该选择。

## DashboardSceneLayout

源码：[类型入口](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L208)。`mode` 与 `preview` 通过 [animatableData](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L212) 连续插值；监测、模式、预览的端点分别为 `(0, 0)`、`(1, 0)`、`(0, 1)`。

- [dimensions(_:_:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L217)：计算实体宽高、详情宽度及舞台高度；宽屏监测按 58%/42% 分配实体与详情，紧凑监测将详情放在实体下方。模式实体宽度最多 500、高度 330；预览实体占满宽度、高度 470。
- [sizeThatFits(proposal:subviews:cache:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L230)：按进度组合舞台、间距及曲线/模式卡片高度。
- [placeSubviews(in:proposal:subviews:cache:)](../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L238)：按固定顺序放置实体、详情、曲线、模式卡片，插值实体中心及其余内容的位置。

## 类型
- [DeviceSelectionMenu](DeviceSelectionMenu/README.md)
- [Theme](Theme/README.md)
- [DashboardPresentation](DashboardPresentation/README.md)
- [PanelView](PanelView/README.md)
- [PanelController](PanelController/README.md)
- [PanelModel](PanelModel/README.md)
