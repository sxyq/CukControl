<a id="sym-cukcontrolapp-cukcontrolapp-body-closure-window-buildinfo-appname-id-monitor-closure-sig1"></a>
# `window buildinfo appname id monitor`

**行为：** 已移除的 SwiftUI `Window` 声明，不再对应当前源码实现。监测窗口现由 `AppDelegate.showDashboardWindow()` 使用 AppKit 创建；当前 `CukControlApp.body` 仅声明 `Settings` 场景和应用命令。
