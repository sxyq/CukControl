<a id="sym-cukcontrolapp-launchdashboard-body-getter-sig1"></a>
# `LaunchDashboard.body`

**签名：** `var body: some View { get }`<br>
**源码：** [CukControlApp.swift:143–147](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlApp.swift#L143-L147)

**职责：** controller 建立后展示主 Dashboard。
**结果：** DashboardView 或空 View；无错误。

**流程：** 读取 controller；传 panel.model 与 WizardController.shared.model。
**状态 / 副作用：** 只读发布状态。
**边界：** controller 为 nil 时不展示主视图。
