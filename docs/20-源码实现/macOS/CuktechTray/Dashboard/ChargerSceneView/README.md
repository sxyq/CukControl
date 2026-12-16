# `ChargerSceneView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift`

MetalKit 视图只在窗口可见且有帧请求时绘制；过渡期间短时开启 60 FPS，完成后暂停。SwiftUI dismantle 路径调用 `ChargerMetalView.tearDown()`，释放 RealityKit renderer、屏幕纹理、drawable、跟踪区与回调。

姿态从当前角度移动到新目标，反向操作接续当前画面；布局改变时重设 drawable 尺寸与摄像机。开启减少动态效果时，`update` 将正在执行的姿态移动直接落到目标并暂停连续绘制。

## 类型
- [ChargerSceneView](ChargerSceneView/README.md)
- [ChargerMetalView](ChargerMetalView/README.md)
- [ChargerPortAnchor](ChargerPortAnchor/README.md)
- [ChargerScreen](ChargerScreen/README.md)
- [ChargerViewpoint](ChargerViewpoint/README.md)
