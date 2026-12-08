<a id="sym-panelview-panelview-chartsection-compact-method-sig1"></a>
# `PanelView.chartSection(compact:)`

**签名：** `private func chartSection(compact: Bool) -> some View`<br>
**源码：** [PanelView.swift:423–438](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L423-L438)

**职责：** 绘制输出趋势标题、时长选择和 PowerChartView。
**状态 / 副作用：** 改模型 chartSeconds、ViewState 端口显示。
**边界：** compact 或 showAllPorts 时 focusedPort nil。

```mermaid
flowchart TD
    A[时间范围 Picker 读取 chartSeconds] --> B[选择后调用 setChartSeconds]
    B --> C[构造 PowerChartView 并按 deviceAddress 重建身份]
    C --> D{compact 或 showAllPorts}
    D -->|是| E[不聚焦单端口]
    D -->|否| F[聚焦 selectedPort]
    E --> G{图表回调有 port}
    F --> G
    G -->|有| H[更新 selectedPort 并关闭 showAllPorts]
    G -->|无| I[启用 showAllPorts]
```

## 闭包
- [vstack-alignment-leading-spacing-compact-8-16](chartsection-compact/closures/vstack-alignment-leading-spacing-compact-8-16.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-sig1)

## 相关实现
- 调用者：[PanelView.compactPanel](compactpanel.md#sym-panelview-panelview-compactpanel-getter-sig1)
- 调用者：[PanelView.dashboardPanel](dashboardpanel.md#sym-panelview-panelview-dashboardpanel-getter-sig1)
- 被调者：[PanelModel.spanLabel(_:)](../PanelModel/spanlabel.md#sym-panelview-panelmodel-spanlabel-method-sig1)
- 被调者：[PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16](chartsection-compact/closures/vstack-alignment-leading-spacing-compact-8-16.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.compactPanel"]
    N0 --> THIS
    N1["PanelView.dashboardPanel"]
    N1 --> THIS
    N2["PanelModel.spanLabel(_:)"]
    THIS --> N2
    THIS["PanelView.chartSection(compact:)"]
```
