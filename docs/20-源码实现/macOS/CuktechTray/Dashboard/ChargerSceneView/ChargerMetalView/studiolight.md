<a id="sym-chargersceneview-chargermetalview-studiolight-method-sig1"></a>
# `ChargerMetalView.studioLight()`

**签名：** `private func studioLight() throws -> CGImage`<br>
**源码：** [ChargerSceneView.swift:1734–1750](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1734-L1750)

**职责：** 生成用于 RealityRenderer 环境光照的 512×256 渐变环境图。
**结果：** CGImage；渐变或 cgImage 转换失败时 throw CocoaError(.fileReadUnknown)。
**状态 / 副作用：** 在调用线程生成环境图像；`startEnvironmentInitialization()` 随后以 MainActor 异步创建 EnvironmentResource。
**边界：** 任一 NSGradient 初始化失败，绘制回调返回 false；CGImage 失败抛错。

```mermaid
flowchart TD
    N0["创建 NSImage 绘制回调"]
    N1["生成背景与柔光渐变"]
    N2["绘制三块区域"]
    N3["取 CGImage，否则抛错"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [let-image-nsimage-size-nssize-width-512-height-256-flipped-false](studiolight/closures/let-image-nsimage-size-nssize-width-512-height-2.md#sym-chargersceneview-chargermetalview-studiolight-closure-let-image-nsimage-size-nssize-width-512-height-256-flipped-false-closure-sig1)

## 相关实现
- 调用者：`startEnvironmentInitialization()`；由 `init()` 与视图重入窗口时启动。
- 被调者：[ChargerMetalView.studioLight().closure@let-image-nsimage-size-nssize-width-512-height-256-flipped-false](studiolight/closures/let-image-nsimage-size-nssize-width-512-height-2.md#sym-chargersceneview-chargermetalview-studiolight-closure-let-image-nsimage-size-nssize-width-512-height-256-flipped-false-closure-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.init()"]
    N0 --> THIS
    N1["ChargerMetalView.draw(in:)"]
    THIS --> N1
    THIS["ChargerMetalView.studioLight()"]
```
