<a id="sym-chargersceneview-chargermetalview-draw-in-method-sig1"></a>
# `ChargerMetalView.draw(in:)`

**签名：** `func draw(in view: MTKView)`<br>
**源码：** [ChargerSceneView.swift:748–853](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L748-L853)

**职责：** 提交单帧 RealityKit 渲染，并推进姿态、插脚及屏幕过渡。
**状态 / 副作用：** 屏幕键变化时按现有 `screenTarget` 复用或生成目标图像；选择键变化时更新端口材质；帧结束清除请求、暂停静态 MTKView，并按需调度端口投影。
**边界：** 仅在视图、窗口和应用均可渲染且 drawable 有效时提交。drawable 缺失时释放资源，并至多排队一次弱引用重试。姿态、插脚或屏幕动画活动时继续绘制；动画结束后暂停。

```mermaid
flowchart TD
    N0["检查 tornDown、可见状态、renderer 与尺寸"]
    N1["缺少 drawable 时暂停、释放并合并一次重试"]
    N2["按活动动画更新模型姿态和插脚"]
    N3["屏幕键变化时复用或生成图像并更新纹理"]
    N4["选择键变化时更新端口材质"]
    N5["调用 renderer.updateAndRender 并 present"]
    N6["清除帧请求；静态时暂停并更新端口投影"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
- [dispatchqueue-main-async](draw-in/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-draw-in-closure-dispatchqueue-main-async-closure-sig1)
- [try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete](draw-in/closures/try-renderer-updateandrender-deltatime-0-camerao.md#sym-chargersceneview-chargermetalview-draw-in-closure-try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete-closure-sig1)

## 相关实现
- 调用者：[ChargerMetalView.studioLight()](studiolight.md#sym-chargersceneview-chargermetalview-studiolight-method-sig1)
- 被调者：[ChargerMetalView.draw(in:).closure@dispatchqueue-main-async](draw-in/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-draw-in-closure-dispatchqueue-main-async-closure-sig1)
- 被调者：[ChargerMetalView.draw(in:).closure@try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete](draw-in/closures/try-renderer-updateandrender-deltatime-0-camerao.md#sym-chargersceneview-chargermetalview-draw-in-closure-try-renderer-updateandrender-deltatime-0-cameraoutput-output-oncomplete-closure-sig1)
- 被调者：[ChargerMetalView.publishPortProjection()](publishportprojection.md#sym-chargersceneview-chargermetalview-publishportprojection-method-sig1)
- 被调者：[ChargerMetalView.reportUnavailable()](reportunavailable.md#sym-chargersceneview-chargermetalview-reportunavailable-method-sig1)
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
- 被调者：[ChargerScreen.panelImage(for:)](../ChargerScreen/panelimage-for.md#sym-chargersceneview-chargerscreen-panelimage-for-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.studioLight()"]
    N0 --> THIS
    N1["ChargerMetalView.publishPortProjection()"]
    THIS --> N1
    N2["ChargerMetalView.reportUnavailable()"]
    THIS --> N2
    N3["ChargerMetalView.requestFrame()"]
    THIS --> N3
    N4["ChargerScreen.panelImage(for:)"]
    THIS --> N4
    THIS["ChargerMetalView.draw(in:)"]
```

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
