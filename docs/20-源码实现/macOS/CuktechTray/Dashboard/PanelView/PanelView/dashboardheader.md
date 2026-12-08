<a id="sym-panelview-panelview-dashboardheader-getter-sig1"></a>
# `PanelView.dashboardHeader`

**签名：** `private var dashboardHeader: some View { get }`<br>
**源码：** [PanelView.swift:356–372](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L356-L372)

**职责：** 显示当前页面标题、连接徽标、模式入口和预览入口。
**状态 / 副作用：** 按钮子项改变 presentation。
**边界：** header 234 宽度用于双按钮区域。

```mermaid
flowchart TD
    N0["标题按 mode/preview/device/monitor 选择"]
    N1["非 compact 显示连接标记"]
    N2["右侧固定两个入口"]
    N3["禁用 transition animation"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](dashboardheader/closures.md)
- [hstack-alignment-center-spacing-12](dashboardheader/closures/hstack-alignment-center-spacing-12.md#sym-panelview-panelview-dashboardheader-closure-hstack-alignment-center-spacing-12-closure-sig1)

## 相关实现
- 被调者：[PanelView.dashboardHeader.closure@hstack-alignment-center-spacing-12](dashboardheader/closures/hstack-alignment-center-spacing-12.md#sym-panelview-panelview-dashboardheader-closure-hstack-alignment-center-spacing-12-closure-sig1)
- 被调者：[PanelView.dashboardHeader.closure@transaction](dashboardheader/closures.md#sym-panelview-panelview-dashboardheader-closure-transaction-closure-sig1)
