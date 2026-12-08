<a id="sym-dashboardview-capturearchivemenu-coordinator-init-initializer-sig1"></a>
# `CaptureArchiveMenu.Coordinator.init(_:)`

**签名：** `init(_ parent: CaptureArchiveMenu)`<br>
**源码：** [DashboardView.swift:278–278](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L278-L278)

**职责：** 保存菜单父值以支持 NSMenuDelegate 和 action。
**结果：** Coordinator。

**流程：** 赋 parent。
**状态 / 副作用：** 持有当前值快照。
**边界：** updateNSView 会替换 parent。
