<a id="sym-panelview-panelview-sceneaction-getter-sig1"></a>
# `PanelView.sceneAction`

**签名：** `private var sceneAction: some View { get }`<br>
**源码：** [PanelView.swift:374–393](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L374-L393)

**职责：** 切换设备预览与监测页面。

**流程：** 按钮在预览时返回 monitor，否则切 preview；图标/文案匹配当前模式。
**状态 / 副作用：** 改变 presentation。
**边界：** 不影响设备状态。

## 闭包
[简单闭包锚点](sceneaction/closures.md)
- [label](sceneaction/closures/label.md#sym-panelview-panelview-sceneaction-closure-label-closure-sig1)

## 相关实现
- 被调者：[PanelView.changeScene(to:)](changescene-to.md#sym-panelview-panelview-changescene-to-method-sig1)
- 被调者：[PanelView.sceneAction.closure@button](sceneaction/closures.md#sym-panelview-panelview-sceneaction-closure-button-closure-sig1)
- 被调者：[PanelView.sceneAction.closure@label](sceneaction/closures/label.md#sym-panelview-panelview-sceneaction-closure-label-closure-sig1)
