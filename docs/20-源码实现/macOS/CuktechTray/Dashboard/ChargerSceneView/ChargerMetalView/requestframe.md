<a id="sym-chargersceneview-chargermetalview-requestframe-method-sig1"></a>
# `ChargerMetalView.requestFrame()`

**签名：** `private func requestFrame()`<br>
**源码：** [ChargerSceneView.swift:291–297](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L291-L297)

**职责：** 标记待绘制帧并在尺寸就绪时请求 needsDisplay。
**状态 / 副作用：** 修改帧请求标志及原生绘制调度状态。
**边界：** 窗口缺失或尺寸无效时保留 frameRequested 并返回。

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
- 调用者：[ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)](update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion.md#sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-method-sig1)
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
