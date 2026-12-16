<a id="sym-panelview-panelview-dashboardheader-getter-sig1"></a>
# `PanelView.dashboardHeader`

**签名：** `private var dashboardHeader: some View { get }`<br>
**源码：** [PanelView.swift:344](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L344)

**职责：** 显示当前页面标题、连接徽标、模式入口和预览入口。
**状态 / 副作用：** 按钮子项改变 presentation。
**边界：** header 234 宽度用于双按钮区域。

**流程：** 标题按 mode、preview、设备名或实时监测选择，使用透明度内容过渡；非 compact 显示连接徽标，右侧保留模式和预览入口。

## 闭包
[简单闭包锚点](dashboardheader/closures.md)
- [hstack-alignment-center-spacing-12](dashboardheader/closures/hstack-alignment-center-spacing-12.md#sym-panelview-panelview-dashboardheader-closure-hstack-alignment-center-spacing-12-closure-sig1)

## 相关实现
- 被调者：[PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12](dashboardheader/closures/hstack-alignment-center-spacing-12.md#sym-panelview-panelview-dashboardheader-closure-hstack-alignment-center-spacing-12-closure-sig1)
