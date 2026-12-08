<a id="sym-chargersceneview-chargersceneview-makensview-context-method-sig1"></a>
# `ChargerSceneView.makeNSView(context:)`

**签名：** `func makeNSView(context: Context) -> ChargerMetalView`<br>
**源码：** [ChargerSceneView.swift:130–135](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L130-L135)

**职责：** 为 SwiftUI representable 创建原生 MTKView。
**结果：** ChargerMetalView；初始化失败时 view.isReady 为 false。
**状态 / 副作用：** 创建 Metal/RealityKit 场景；可能排入主队列通知。
**边界：** Renderer 初始化失败后仍返回降级 view，由上层切换平面画面。

```mermaid
flowchart TD
    N0["创建 view"]
    N1["设置 onUnavailable"]
    N2["未就绪时异步通知 unavailable"]
    N3["返回 view"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [if-view-isready-dispatchqueue-main-async](makensview-context/closures/if-view-isready-dispatchqueue-main-async.md#sym-chargersceneview-chargersceneview-makensview-context-closure-if-view-isready-dispatchqueue-main-async-closure-sig1)

## 相关实现
- 被调者：[ChargerSceneView.makeNSView(context:).closure@if-view-isready-dispatchqueue-main-async](makensview-context/closures/if-view-isready-dispatchqueue-main-async.md#sym-chargersceneview-chargersceneview-makensview-context-closure-if-view-isready-dispatchqueue-main-async-closure-sig1)
