<a id="sym-panelview-panelview-modeentry-getter-sig1"></a>
# `PanelView.modeEntry`

**签名：** `private var modeEntry: some View { get }`<br>
**源码：** [PanelView.swift:440–458](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L440-L458)

**职责：** 进入充电模式选择或返回监测。

**流程：** 点击调用 changeScene(mode/monitor)；未处于模式时显示当前模式名或“充电模式”。
**状态 / 副作用：** 改 presentation。
**边界：** 断连显示通用入口文案。

## 闭包
[简单闭包锚点](modeentry/closures.md)
- [button-changescene-to-selectingmode-monitor-mode-label](modeentry/closures/button-changescene-to-selectingmode-monitor-mode.md#sym-panelview-panelview-modeentry-closure-button-changescene-to-selectingmode-monitor-mode-label-closure-sig1)

## 相关实现
- 被调者：[SceneMode.name(_:)](../../../../CuktechCore/Protocol/MIoT/Models/SceneMode/name.md#sym-models-scenemode-name-method-sig1)
- 被调者：[PanelView.changeScene(to:)](changescene-to.md#sym-panelview-panelview-changescene-to-method-sig1)
- 被调者：[PanelView.modeEntry.closure@button](modeentry/closures.md#sym-panelview-panelview-modeentry-closure-button-closure-sig1)
- 被调者：[PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label](modeentry/closures/button-changescene-to-selectingmode-monitor-mode.md#sym-panelview-panelview-modeentry-closure-button-changescene-to-selectingmode-monitor-mode-label-closure-sig1)

```mermaid
flowchart LR
    N0["SceneMode.name(_:)"]
    THIS --> N0
    N1["PanelView.changeScene(to:)"]
    THIS --> N1
    THIS["PanelView.modeEntry"]
```
