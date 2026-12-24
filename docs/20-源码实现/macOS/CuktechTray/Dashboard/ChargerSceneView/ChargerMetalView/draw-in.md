<a id="sym-chargersceneview-chargermetalview-draw-in-method-sig1"></a>
# `ChargerMetalView.draw(in:)`

**签名：** `func draw(in view: MTKView)`<br>
**源码：** [ChargerSceneView.swift:936–1071](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L936-L1071)

**职责：** 提交单帧 RealityKit 渲染，并推进姿态、插脚及屏幕过渡。
**状态 / 副作用：** 屏幕键变化时复用或生成目标图像；动画通过持久 sRGB 混合缓冲生成当前帧，同一 TextureResource 按 30 Hz 上限同步更新，190 ms 到期直接写入目标终帧。端口材质变化后更新选择状态；帧统计跨线程加锁。
**边界：** 仅在视图、窗口、环境资源和 drawable 均可用时提交。drawable 缺失时释放资源并合并一次弱引用重试；动画期间持续绘制，静止时暂停。完成回调只捕获 drawable、计数器及日志对象。

```mermaid
flowchart TD
    N0["检查 tornDown、可见状态、renderer 与尺寸"]
    N1["缺少 drawable 时暂停、释放并合并一次重试"]
    N2["按活动动画更新模型姿态和插脚"]
    N3["复用混合缓冲并限频更新同一屏幕纹理"]
    N4["选择键变化时更新端口材质"]
    N5["调用 renderer.updateAndRender 并 present"]
    N6["记录完成；清除帧请求，静态时暂停并更新端口投影"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
- [dispatchqueue-main-async](draw-in/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-draw-in-closure-dispatchqueue-main-async-closure-sig1)

## 相关实现
- 框架回调：MTKViewDelegate 在请求绘制时调用 `draw(in:)`。
- 被调者：[ChargerMetalView.draw(in:).closure@dispatchqueue-main-async](draw-in/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-draw-in-closure-dispatchqueue-main-async-closure-sig1)
- 被调者：[ChargerMetalView.publishPortProjection(force:)](publishportprojection-force.md#sym-chargersceneview-chargermetalview-publishportprojection-force-method-sig1)
- 被调者：[ChargerMetalView.reportUnavailable()](reportunavailable.md#sym-chargersceneview-chargermetalview-reportunavailable-method-sig1)
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
- 被调者：[ChargerScreen.panelImage(for:)](../ChargerScreen/panelimage-for.md#sym-chargersceneview-chargerscreen-panelimage-for-method-sig1)

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
