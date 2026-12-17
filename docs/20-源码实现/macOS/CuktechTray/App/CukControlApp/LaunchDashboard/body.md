<a id="sym-cukcontrolapp-launchdashboard-body-getter-sig1"></a>
# `LaunchDashboard.body`

**签名：** `var body: some View { get }`<br>
**源码：** [CukControlApp.swift:146–164](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L146-L164)

**职责：** controller 建立后展示主 Dashboard。
**结果：** DashboardView 或空 View；无错误。

**流程：** 读取 controller；传 panel.model 与 WizardController.shared.model。
**状态 / 副作用：** 窗口关闭通知将 `monitorVisible` 复位，并在下一轮主队列把 `dashboardPresented` 置为 false，让 SwiftUI 在窗口关闭回调返回后释放 Dashboard。
**边界：** controller 为 nil 时不展示主视图。

**窗口关闭闭包：** [关闭通知与延后释放](body/closures/group-background-monitorwindow.md#sym-cukcontrolapp-launchdashboard-body-closure-group-closure-background-monitorwindowlifetime-onclose-closure-sig1)
