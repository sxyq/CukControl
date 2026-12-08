<a id="sym-panelview-panelview-powerreadout-getter-sig1"></a>
# `PanelView.powerReadout`

**签名：** `private var powerReadout: some View { get }`<br>
**源码：** [PanelView.swift:275–288](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L275-L288)

**职责：** 显示实时总输出数值和颜色等级。
**边界：** 断连不显示旧总功率。

```mermaid
flowchart TD
    N0["未连接显示破折号"]
    N1["连接时 WattStyle.format"]
    N2["Theme.color(totalColor)"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [hstack-alignment-firsttextbaseline-spacing-7](powerreadout/closures/hstack-alignment-firsttextbaseline-spacing-7.md#sym-panelview-panelview-powerreadout-closure-hstack-alignment-firsttextbaseline-spacing-7-closure-sig1)

## 相关实现
- 被调者：[WattStyle.format(_:)](../../../../CuktechCore/Protocol/MIoT/Models/WattStyle/format.md#sym-models-wattstyle-format-method-sig1)
- 被调者：[PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7](powerreadout/closures/hstack-alignment-firsttextbaseline-spacing-7.md#sym-panelview-panelview-powerreadout-closure-hstack-alignment-firsttextbaseline-spacing-7-closure-sig1)
- 被调者：[Theme.color(_:)](../Theme/color.md#sym-panelview-theme-color-method-sig1)

```mermaid
flowchart LR
    N0["WattStyle.format(_:)"]
    THIS --> N0
    N1["Theme.color(_:)"]
    THIS --> N1
    THIS["PanelView.powerReadout"]
```
