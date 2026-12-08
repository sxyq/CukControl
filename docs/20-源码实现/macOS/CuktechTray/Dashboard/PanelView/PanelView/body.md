<a id="sym-panelview-panelview-body-getter-sig1"></a>
# `PanelView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [PanelView.swift:290–296](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L290-L296)

**职责：** 根据固定宽度配置选择菜单栏紧凑面板或独立窗口面板。

**流程：** fixedCompactWidth 时 compactPanel 固定 378，否则 dashboardPanel；统一 tint/font。
**边界：** compact 默认 true；DashboardView 显式传 false 固定宽度标记。

## 闭包
- [group](body/closures/group.md#sym-panelview-panelview-body-closure-group-closure-sig1)

## 相关实现
- 被调者：[PanelView.body.closure@group](body/closures/group.md#sym-panelview-panelview-body-closure-group-closure-sig1)
