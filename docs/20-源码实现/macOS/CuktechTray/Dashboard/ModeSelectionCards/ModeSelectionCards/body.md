<a id="sym-modeselectioncards-modeselectioncards-body-getter-sig1"></a>
# `ModeSelectionCards.body`

**签名：** `var body: some View { get }`<br>
**源码：** [ModeSelectionCards.swift:10–28](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#L10-L28)

**职责：** 显示连接/当前模式状态行和自适应模式卡网格。
**状态 / 副作用：** 只读 model；模式卡按钮由子方法处理。
**边界：** sceneMode 0 显示等待回读；reduceMotion 时关闭动画。

```mermaid
flowchart TD
    N0["状态行按 busy、未连接、sceneMode=0、当前模式分支"]
    N1["ViewThatFits 先选四列，空间不足时两列"]
    N2["边框/背景及模式变化动画"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [vstack-alignment-leading-spacing-16](body/closures/vstack-alignment-leading-spacing-16.md#sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-sig1)

## 相关实现
- 被调者：[SceneMode.name(_:)](../../../../CuktechCore/Protocol/MIoT/Models/SceneMode/name.md#sym-models-scenemode-name-method-sig1)
- 被调者：[ModeSelectionCards.body.closure@vstack-alignment-leading-spacing-16](body/closures/vstack-alignment-leading-spacing-16.md#sym-modeselectioncards-modeselectioncards-body-closure-vstack-alignment-leading-spacing-16-closure-sig1)
- 被调者：[ModeSelectionCards.options(columns:)](options-columns.md#sym-modeselectioncards-modeselectioncards-options-columns-method-sig1)

```mermaid
flowchart LR
    N0["SceneMode.name(_:)"]
    THIS --> N0
    N1["ModeSelectionCards.options(columns:)"]
    THIS --> N1
    THIS["ModeSelectionCards.body"]
```
