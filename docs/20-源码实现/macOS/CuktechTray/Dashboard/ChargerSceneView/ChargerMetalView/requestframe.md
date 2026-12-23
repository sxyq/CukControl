<a id="sym-chargersceneview-chargermetalview-requestframe-method-sig1"></a>
# `ChargerMetalView.requestFrame()`

**签名：** `private func requestFrame()`<br>
**源码：** [ChargerSceneView.swift:611–624](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L611-L624)

**职责：** 有可见状态变化且不存在待绘制帧时请求一帧；静置期间保留 MTKView 暂停。
**状态 / 副作用：** 设置 `frameRequested` 与 `needsDisplay`；计数只递增新建的帧请求。
**边界：** 同一个待绘制周期的重复调用直接返回；窗口或尺寸未就绪时不提交绘制。

```mermaid
flowchart TD
    N0["置 frameRequested"]
    N1["要求 window 和正尺寸"]
    N2["以 backing scale 计算目标 drawableSize"]
    N3["尺寸未同步时标 needsLayout，否则 needsDisplay"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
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
