<a id="sym-panelview-panelview-entitysection-getter-sig1"></a>
# `PanelView.entitySection`

**签名：** `private var entitySection: some View { get }`<br>
**源码：** [PanelView.swift:729–759](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L729-L759)

**职责：** 使用 DashboardSceneLayout 连续变换监测、模式与预览的设备区域。
**状态 / 副作用：** 保留模型、详情、曲线、模式卡片；选择端口更新详情。
**边界：** 隐藏内容不接受点击，不进入辅助功能范围。

**流程：** 固定声明实体、详情、曲线、模式卡片四个子视图；由布局插值位置和尺寸，以透明度切换内容。实体收到 `presentationState` 与 `sceneMetrics`；其端口 Binding 只写入 `selectedPort`，曲线激活取决于监测进度和窗口可见性。

## 相关实现
- [DashboardSceneLayout](../README.md#dashboardscenelayout)
- [DeviceEntityView.body](../../DeviceEntityView/DeviceEntityView/body.md#sym-deviceentityview-deviceentityview-body-getter-sig1)
- [PanelView.selectedPortDetails](selectedportdetails.md#sym-panelview-panelview-selectedportdetails-getter-sig1)
- [PanelView.chartSection(compact:active:)](chartsection-compact-active.md#sym-panelview-panelview-chartsection-compact-active-method-sig1)
