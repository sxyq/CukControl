# `ChargerSceneView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift`

MetalKit 视图只在窗口可见且有帧请求时绘制；静态画面按需提交，姿态过渡期间由 MTKView 驱动更新。屏幕目标图像按渲染键缓存；绘制尺寸只在视图大小或 backing scale 改变时更新。窗口关闭及 SwiftUI dismantle 路径都会调用 `ChargerMetalView.tearDown()`，释放 RealityKit renderer、屏幕纹理、drawable、跟踪区与回调。本轮未测 GPU 用量或帧率。

姿态从当前角度移动到新目标，反向操作接续当前画面；布局改变时重设 drawable 尺寸与摄像机。开启减少动态效果时，`update` 将正在执行的姿态移动直接落到目标并暂停连续绘制。

## 类型
- [ChargerSceneView](ChargerSceneView/README.md)
- [ChargerMetalView](ChargerMetalView/README.md)
- [ChargerPortAnchor](ChargerPortAnchor/README.md)
- [ChargerScreen](ChargerScreen/README.md)
- [ChargerViewpoint](ChargerViewpoint/README.md)
