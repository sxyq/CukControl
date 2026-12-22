# `WindowBackdrop.swift`

源码：`src/macos/Sources/CuktechTray/Shared/WindowBackdrop.swift`

窗口背景沿用 `NSVisualEffectView` 系统材质；监测窗口左侧与详情区分别延伸到标题栏安全区域，材质跟随窗口激活状态。仅 `clearsWindowBackground` 为真的全尺寸内容窗口会改变 NSWindow 底色；监测窗口背景视图不改变整个窗口透明属性。

## 类型
- [WindowBackdrop](WindowBackdrop/README.md)
