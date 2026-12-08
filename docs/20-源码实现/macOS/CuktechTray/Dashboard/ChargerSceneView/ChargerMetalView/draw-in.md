<a id="sym-chargersceneview-chargermetalview-draw-in-method-sig1"></a>
# `ChargerMetalView.draw(in:)`

**签名：** `func draw(in view: MTKView)`<br>
**源码：** [ChargerSceneView.swift:332–400](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L332-L400)

**职责：** 提交单帧 RealityKit 渲染，并同步屏幕纹理、端口材质和端口锚点。
**状态 / 副作用：** 呈交 drawable；改 texture/material、渲染缓存、frameRequested、renderedSize；失败时 NSLog 并报告 unavailable。
**边界：** 非活动窗口只有显式帧或尺寸变化才绘制；drawable 为空时仅排一个主队列重绘请求。

```mermaid
flowchart TD
    N0["先判 renderer、活动/请求帧、窗口可见和尺寸"]
    N1["drawable 不存在时释放并最多排一个 retry"]
    N2["更新平滑姿态"]
    N3["文字变化时替换面板纹理"]
    N4["选择变化时逐端口改材质"]
    N5["调用 renderer.updateAndRender，completion present"]
    N6["提交缓存状态并发布端口坐标"]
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
