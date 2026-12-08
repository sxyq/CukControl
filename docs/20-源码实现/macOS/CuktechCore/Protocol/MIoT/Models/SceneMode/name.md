<a id="sym-models-scenemode-name-method-sig1"></a>
# `SceneMode.name(_:)`

**签名：** `public static func name(_ value: Int) -> String`<br>
**源码：** [Models.swift:59–62](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L59-L62)

**职责：** 把模式码转为界面名称。
**结果：** 匹配名称；0 为“未读取”；未知值为“模式 n”。；CSV 返回语义：String

**流程：** 先处理 0，再在 all 找首个相同 value，否则拼未知文案。
**边界：** 只识别 all 中列出的 1…4 与 0 特例。

## 闭包
- [return-all-first](name/closures/return-all-first.md#sym-models-scenemode-name-closure-return-all-first-closure-sig1)

## 相关实现
- 调用者：[DeviceSnapshot.sceneName](../DeviceSnapshot/scenename.md#sym-models-devicesnapshot-scenename-getter-sig1)
- 调用者：[ModeSelectionCards.body](../../../../../CuktechTray/Dashboard/ModeSelectionCards/ModeSelectionCards/body.md#sym-modeselectioncards-modeselectioncards-body-getter-sig1)
- 调用者：[ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16](../../../../../CuktechTray/Dashboard/ModeSelectionCards/ModeSelectionCards/body/closures/vstack-alignment-leading-spacing-16.md#sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-sig1)
- 调用者：[ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16.closure@hstack-spacing-9](../../../../../CuktechTray/Dashboard/ModeSelectionCards/ModeSelectionCards/body/closures/nment-leading-spacing-16-hstack-spacing-9.md#sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-hstack-spacing-9-closure-sig1)
- 调用者：[PanelView.modeEntry](../../../../../CuktechTray/Dashboard/PanelView/PanelView/modeentry.md#sym-panelview-panelview-modeentry-getter-sig1)
- 调用者：[PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label](../../../../../CuktechTray/Dashboard/PanelView/PanelView/modeentry/closures/button-changescene-to-selectingmode-monitor-mode.md#sym-panelview-panelview-modeentry-closure-button-changescene-to-selectingmode-monitor-mode-label-closure-sig1)
- 调用者：[PanelView.modeEntry.closure@button-changescene-to-selectingmode-monitor-mode-label.closure@hstack-spacing-6](../../../../../CuktechTray/Dashboard/PanelView/PanelView/modeentry/closures/gmode-monitor-mode-label-hstack-spacing-6.md#sym-panelview-panelview-modeentry-closure-button-changescene-to-selectingmode-monitor-mode-label-closure-hstack-spacing-6-closure-sig1)
- 被调者：[SceneMode.name(_:).closure@return-all-first](name/closures/return-all-first.md#sym-models-scenemode-name-closure-return-all-first-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceSnapshot.sceneName"]
    N0 --> THIS
    N1["ModeSelectionCards.body"]
    N1 --> THIS
    N2["PanelView.modeEntry"]
    N2 --> THIS
    THIS["SceneMode.name(_:)"]
```

**测试：** [testSceneNames · ModelsTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/ModelsTests.swift)
