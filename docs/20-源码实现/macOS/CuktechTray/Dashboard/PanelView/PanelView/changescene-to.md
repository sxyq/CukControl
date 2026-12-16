<a id="sym-panelview-panelview-changescene-to-method-sig1"></a>
# `PanelView.changeScene(to:)`

**签名：** `private func changeScene(to next: DashboardPresentation)`<br>
**源码：** [PanelView.swift:453](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L453)

**职责：** 使用 DashboardPresentation 的 0.38 秒动画切换 presentation，驱动布局和实体进度插值。
**状态 / 副作用：** 更新 ViewState presentation。
**边界：** reduceMotion 时不加动画。

```mermaid
stateDiagram-v2
    [*] --> monitor
    monitor --> mode: modeEntry
    mode --> monitor: 返回监测
    preview --> mode: modeEntry
    monitor --> preview: sceneAction
    mode --> preview: sceneAction
    preview --> monitor: 返回监测
    note right of mode: 选择器展示 ModeSelectionCards
    note right of preview: 展示设备预览并隐藏曲线与采集横幅
```

## 闭包
[简单闭包锚点](changescene-to/closures.md)

## 相关实现
- 调用者：[PanelView.modeEntry](modeentry.md#sym-panelview-panelview-modeentry-getter-sig1)
- 调用者：[PanelView.sceneAction](sceneaction.md#sym-panelview-panelview-sceneaction-getter-sig1)
- 被调者：[PanelView.changeScene(to:).closure@withanimation-reducemotion-nil-dashboardpresentation-animation](changescene-to/closures.md#sym-panelview-panelview-changescene-to-closure-withanimation-reducemotion-nil-dashboardpresentation-animation-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.modeEntry"]
    N0 --> THIS
    N1["PanelView.sceneAction"]
    N1 --> THIS
    THIS["PanelView.changeScene(to:)"]
```
