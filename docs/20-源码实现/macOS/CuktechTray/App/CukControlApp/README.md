# `CukControlApp.swift`

源码：`src/macos/Sources/CuktechTray/App/CukControlApp.swift`

AppDelegate 长期持有 LaunchState 和 TrayController。监测窗口由 `AppDelegate.showDashboardWindow()` 创建为 AppKit `NSWindow`；Dock 重开、菜单栏命令和 ⌘1 调用同一入口，并在打开时从设备同步当前快照。关闭时结束关联的 `ChargerMetalView`，释放窗口引用，并在关闭回调后的主队列解除内容控制器；重新打开时重建 DashboardView。SwiftUI `Settings` 场景仅保留应用菜单命令。

监测窗保留 `window.title` 应用语义名并以 `titleVisibility = .hidden` 隐藏重复标题；使用 `fullSizeContentView` 和透明标题栏背景，系统红绿灯及原生工具栏保留。窗口由左侧与详情区的 `WindowBackdrop` 分别绘制系统材质至顶部。

## 类型
- [AppDelegate](AppDelegate/README.md)
- [LaunchState](LaunchState/README.md)
- [CukControlApp](CukControlApp/README.md)
