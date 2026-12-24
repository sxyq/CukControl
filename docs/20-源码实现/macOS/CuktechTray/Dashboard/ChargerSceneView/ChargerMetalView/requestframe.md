<a id="sym-chargersceneview-chargermetalview-requestframe-method-sig1"></a>
# `ChargerMetalView.requestFrame()`

**签名：** `private func requestFrame()`<br>
**源码：** [ChargerSceneView.swift:765–795](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L765-L795)

**职责：** 环境与窗口就绪后按需请求一帧；静止时保持 MTKView 暂停，活动动画时启用连续绘制。
**状态 / 副作用：** 记录请求、合并和延迟计数；窗口、环境、像素尺寸未就绪时保留一个待绘标记，待 layout 或环境任务完成后提交。
**边界：** 同一待绘周期合并重复请求；销毁后直接返回。

```mermaid
flowchart TD
    N0["统计请求并确认视图、窗口、环境就绪"]
    N1["未就绪则保留待绘标记并计延迟"]
    N2["按 backing scale 比对 drawableSize"]
    N3["尺寸不同则安排 layout"]
    N4["同步动画状态并合并重复帧"]
    N5["设置 needsDisplay"]
    N0 --> N1
    N0 --> N2
    N2 --> N3
    N2 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[ChargerMetalView.applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)
- 调用者：[ChargerMetalView.draw(in:)](draw-in.md#sym-chargersceneview-chargermetalview-draw-in-method-sig1)
- 调用者：[ChargerMetalView.layout()](layout.md#sym-chargersceneview-chargermetalview-layout-method-sig1)
- 调用者：[ChargerMetalView.mtkView(_:drawableSizeWillChange:)](mtkview-drawablesizewillchange.md#sym-chargersceneview-chargermetalview-mtkview-drawablesizewillchange-method-sig1)
- 调用者：[ChargerMetalView.redisplay(_:)](redisplay.md#sym-chargersceneview-chargermetalview-redisplay-method-sig1)
- 调用者：[ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:sceneVisible:)](update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-scenevisible.md#sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-scenevisible-method-sig1)
- 调用者：[ChargerMetalView.viewDidChangeBackingProperties()](viewdidchangebackingproperties.md#sym-chargersceneview-chargermetalview-viewdidchangebackingproperties-method-sig1)
- 调用者：[ChargerMetalView.viewDidMoveToWindow()](viewdidmovetowindow.md#sym-chargersceneview-chargermetalview-viewdidmovetowindow-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.applyPose()"]
    N0 --> THIS
    N1["ChargerMetalView.draw(in:)"]
    N1 --> THIS
    N2["ChargerMetalView.layout()"]
    N2 --> THIS
    N3["ChargerMetalView.mtkView(_:drawableSizeWillChange:)"]
    N3 --> THIS
    N4["ChargerMetalView.redisplay(_:)"]
    N4 --> THIS
    N5["ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoi..."]
    N5 --> THIS
    N6["ChargerMetalView.viewDidChangeBackingProperties()"]
    N6 --> THIS
    N7["ChargerMetalView.viewDidMoveToWindow()"]
    N7 --> THIS
    THIS["ChargerMetalView.requestFrame()"]
```
