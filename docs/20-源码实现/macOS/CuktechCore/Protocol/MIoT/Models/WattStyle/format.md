<a id="sym-models-wattstyle-format-method-sig1"></a>
# `WattStyle.format(_:)`

**签名：** `public static func format(_ w: Double) -> String`<br>
**源码：** [Models.swift:43–45](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L43-L45)

**职责：** 格式化功率数字但不加单位。
**结果：** String；不抛错。；CSV 返回语义：String

**流程：** 100 W 起格式零位小数；其余一位小数。
**状态 / 副作用：** 分配字符串。
**边界：** 阈值为 w>=100。

## 相关实现
- 调用者：[WattStyle.text(_:)](text.md#sym-models-wattstyle-text-method-sig1)
- 调用者：[ChargerScreen.values(for:)](../../../../../CuktechTray/Dashboard/ChargerSceneView/ChargerScreen/values-for.md#sym-chargersceneview-chargerscreen-values-for-method-sig1)
- 调用者：[PanelView.powerReadout](../../../../../CuktechTray/Dashboard/PanelView/PanelView/powerreadout.md#sym-panelview-panelview-powerreadout-getter-sig1)
- 调用者：[PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7](../../../../../CuktechTray/Dashboard/PanelView/PanelView/powerreadout/closures/hstack-alignment-firsttextbaseline-spacing-7.md#sym-panelview-panelview-powerreadout-closure-hstack-alignment-firsttextbaseline-spacing-7-closure-sig1)

```mermaid
flowchart LR
    N0["WattStyle.text(_:)"]
    N0 --> THIS
    N1["ChargerScreen.values(for:)"]
    N1 --> THIS
    N2["PanelView.powerReadout"]
    N2 --> THIS
    THIS["WattStyle.format(_:)"]
```
