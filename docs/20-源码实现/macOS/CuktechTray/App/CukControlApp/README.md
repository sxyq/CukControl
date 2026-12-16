# `CukControlApp.swift`

源码：`src/macos/Sources/CuktechTray/App/CukControlApp.swift`

AppDelegate 长期持有 LaunchState 和 TrayController。监测窗口由 `Window(id: "monitor")` 创建；Dock 重开、菜单栏命令和 ⌘1 调用同一个打开入口，并在打开时从设备同步当前快照。窗口关闭通知将根内容切换为空视图；状态变更延至窗口关闭回调返回后的主队列，重新打开时重建 DashboardView。

## 类型
- [AppDelegate](AppDelegate/README.md)
- [LaunchDashboard](LaunchDashboard/README.md)
- [MonitorWindowSizing](MonitorWindowSizing/README.md)
- [LaunchState](LaunchState/README.md)
- [CukControlApp](CukControlApp/README.md)
