<a id="sym-panelview-panelview-dashboardpanel-getter-sig1"></a>
# `PanelView.dashboardPanel`

**签名：** `private var dashboardPanel: some View { get }`<br>
**源码：** [PanelView.swift:328–354](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L328-L354)

**职责：** 构造独立监测窗口内滚动的实体/模式/曲线/采集内容。
**状态 / 副作用：** onChange 写 showAllPorts；子控件可提交设备命令。
**边界：** preview 隐藏 chart/capture；mode 显示 ModeSelectionCards。

```mermaid
flowchart TD
    A[构造 Dashboard] --> B{设备未连接}
    B -->|是| C[显示 connectionBanner]
    B -->|否| D[跳过连接横幅]
    C --> E[显示 entitySection]
    D --> E
    E --> F{展示模式为 mode}
    F -->|是| G[显示 ModeSelectionCards]
    F -->|否| H{展示模式不是 preview}
    H -->|是| I[显示 chartSection]
    H -->|否| J[隐藏曲线]
    G --> K{展示模式不是 preview}
    I --> K
    J --> K
    K -->|是| L[显示采集横幅]
    K -->|否| M[隐藏采集横幅]
    L --> N[按需显示反馈与错误]
    M --> N
    N --> O[selectedPort 变化时清除 showAllPorts]
```

## 闭包
[简单闭包锚点](dashboardpanel/closures.md)
- [vstack-alignment-leading-spacing-14](dashboardpanel/closures/vstack-alignment-leading-spacing-14.md#sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-sig1)

## 相关实现
- 被调者：[PanelView.captureBanner(compact:)](capturebanner-compact.md#sym-panelview-panelview-capturebanner-compact-method-sig1)
- 被调者：[PanelView.chartSection(compact:)](chartsection-compact.md#sym-panelview-panelview-chartsection-compact-method-sig1)
- 被调者：[PanelView.connectionBanner(compact:)](connectionbanner-compact.md#sym-panelview-panelview-connectionbanner-compact-method-sig1)
- 被调者：[PanelView.dashboardPanel.closure@onchange-of-selectedport](dashboardpanel/closures.md#sym-panelview-panelview-dashboardpanel-closure-onchange-of-selectedport-closure-sig1)
- 被调者：[PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14](dashboardpanel/closures/vstack-alignment-leading-spacing-14.md#sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.captureBanner(compact:)"]
    THIS --> N0
    N1["PanelView.chartSection(compact:)"]
    THIS --> N1
    N2["PanelView.connectionBanner(compact:)"]
    THIS --> N2
    THIS["PanelView.dashboardPanel"]
```
