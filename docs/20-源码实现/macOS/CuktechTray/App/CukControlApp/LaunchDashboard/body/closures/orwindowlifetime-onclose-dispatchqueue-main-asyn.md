<a id="sym-cukcontrolapp-launchdashboard-body-closure-group-closure-background-monitorwindowlifetime-onclose-closure-dispatchqueue-main-async-closure-sig1"></a>
# `LaunchDashboard.body` 主队列状态更新

**签名：** `closure(owner:)`<br>
**源码：** [CukControlApp.swift:151–154](../../../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L151-L154)

**职责：** 窗口关闭通知返回后，将 `monitorVisible` 与 `dashboardPresented` 复位，释放 Dashboard 内容。
**并发：** 主队列异步闭包；弱引用 `LaunchState`。
