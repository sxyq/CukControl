<a id="sym-panelview-panelview-chartsection-compact-method-sig1"></a>
# `PanelView.chartSection(compact:)`

**签名：** `private func chartSection(compact: Bool) -> some View`<br>
**源码：** [PanelView.swift:411](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L411)

**职责：** 绘制输出趋势标题、时长选择和 PowerChartView。
**状态 / 副作用：** 时间选择调用 setChartSeconds；图例回调写 focusedPort，有端口编号时同时更新详情 selectedPort。
**边界：** compact 始终传 nil；独立窗口传 focusedPort，初值 nil 显示全部，1...4 显示单口。

**流程：** 构造标题、时间范围 Picker 与 PowerChartView，以 deviceAddress 设置图表身份。选择“全部”清空 focusedPort 并保留详情端口；选择单口同时联动详情。

## 闭包
- [vstack-alignment-leading-spacing-compact-8-16](chartsection-compact/closures/vstack-alignment-leading-spacing-compact-8-16.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-sig1)

## 相关实现
- 调用者：[PanelView.compactPanel](compactpanel.md#sym-panelview-panelview-compactpanel-getter-sig1)
- 调用者：[PanelView.entitySection](entitysection.md#sym-panelview-panelview-entitysection-getter-sig1)
- 被调者：[PanelModel.spanLabel(_:)](../PanelModel/spanlabel.md#sym-panelview-panelmodel-spanlabel-method-sig1)
- 被调者：[PanelView.chartSection(compact:).closure@vstack-alignment-leading-spacing-compact-8-16](chartsection-compact/closures/vstack-alignment-leading-spacing-compact-8-16.md#sym-panelview-panelview-chartsection-compact-closure-vstack-alignment-leading-spacing-compact-8-16-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.compactPanel"]
    N0 --> THIS
    N1["PanelView.entitySection"]
    N1 --> THIS
    N2["PanelModel.spanLabel(_:)"]
    THIS --> N2
    THIS["PanelView.chartSection(compact:)"]
```
