<a id="sym-panelview-panelview-compactpanel-getter-sig1"></a>
# `PanelView.compactPanel`

**签名：** `private var compactPanel: some View { get }`<br>
**源码：** [PanelView.swift:638–666](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L638-L666)

**职责：** 构造 378px 菜单栏面板，呈现设备、总功率、四口列表、短曲线和快捷动作。
**状态 / 副作用：** 展开行、筛选和按钮状态写 ViewState/model。
**边界：** compact 布局高度依内容滚动环境。

```mermaid
flowchart TD
    N0["header"]
    N1["总功率"]
    N2["连接提示"]
    N3["四个 PortMonitorRow"]
    N4["合并提示"]
    N5["compact chart/capture banner"]
    N6["feedback/error"]
    N7["compactActions"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 闭包
- [vstack-alignment-leading-spacing-12](compactpanel/closures/vstack-alignment-leading-spacing-12.md#sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-sig1)

## 相关实现
- 被调者：[PanelView.captureBanner(compact:)](capturebanner-compact.md#sym-panelview-panelview-capturebanner-compact-method-sig1)
- 被调者：[PanelView.chartSection(compact:active:)](chartsection-compact-active.md#sym-panelview-panelview-chartsection-compact-active-method-sig1)
- 被调者：[PanelView.compactPanel.closure@vstack-alignment-leading-spacing-12](compactpanel/closures/vstack-alignment-leading-spacing-12.md#sym-panelview-panelview-compactpanel-closure-vstack-alignment-leading-spacing-12-closure-sig1)
- 被调者：[PanelView.connectionBanner(compact:)](connectionbanner-compact.md#sym-panelview-panelview-connectionbanner-compact-method-sig1)

```mermaid
flowchart LR
    N0["PanelView.captureBanner(compact:)"]
    THIS --> N0
    N1["PanelView.chartSection(compact:active:)"]
    THIS --> N1
    N2["PanelView.connectionBanner(compact:)"]
    THIS --> N2
    THIS["PanelView.compactPanel"]
```
