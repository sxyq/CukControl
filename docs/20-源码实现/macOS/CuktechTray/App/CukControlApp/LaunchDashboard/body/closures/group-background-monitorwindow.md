<a id="sym-cukcontrolapp-launchdashboard-body-closure-group-closure-background-monitorwindowlifetime-onclose-closure-sig1"></a>
# `LaunchDashboard.body` 窗口关闭闭包

**签名：** `closure(onClose:)`<br>
**源码：** [CukControlApp.swift:150–154](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L150-L154)

**职责：** 收到 `NSWindow.willCloseNotification` 后，转交状态复位给主队列闭包。
**边界：** 不在 AppKit 关闭回调中同步拆除 SwiftUI 窗口树。

**被调者：** [主队列状态更新闭包](orwindowlifetime-onclose-dispatchqueue-main-asyn.md#sym-cukcontrolapp-launchdashboard-body-closure-group-closure-background-monitorwindowlifetime-onclose-closure-dispatchqueue-main-async-closure-sig1)
