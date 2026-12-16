# `ChargerSceneView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift`

MetalKit 视图只在窗口可见且有帧请求时绘制；过渡期间短时开启 60 FPS，完成后暂停。SwiftUI dismantle 路径调用 `ChargerMetalView.tearDown()`，释放 RealityKit renderer、屏幕纹理、drawable、跟踪区与回调。

## 类型
- [ChargerSceneView](ChargerSceneView/README.md)
- [ChargerMetalView](ChargerMetalView/README.md)
- [ChargerPortAnchor](ChargerPortAnchor/README.md)
- [ChargerScreen](ChargerScreen/README.md)
- [ChargerViewpoint](ChargerViewpoint/README.md)
