# `CukControlApp.swift`

源码：`src/macos/Sources/CuktechTray/App/CukControlApp.swift`

AppDelegate 长期持有 LaunchState 和 TrayController。监测窗口由 `AppDelegate.showDashboardWindow()` 创建为 AppKit `NSWindow`；Dock 重开、菜单栏命令和 ⌘1 调用同一入口，并在打开时从设备同步当前快照。关闭时结束关联的 `ChargerMetalView`，释放窗口引用，并在关闭回调后的主队列解除内容控制器；重新打开时重建 DashboardView。SwiftUI `Settings` 场景仅保留应用菜单命令。

## 类型
- [AppDelegate](AppDelegate/README.md)
- [LaunchState](LaunchState/README.md)
- [CukControlApp](CukControlApp/README.md)
