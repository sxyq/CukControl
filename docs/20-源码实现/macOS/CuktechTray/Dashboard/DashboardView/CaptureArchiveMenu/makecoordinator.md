<a id="sym-dashboardview-capturearchivemenu-makecoordinator-method-sig1"></a>
# `CaptureArchiveMenu.makeCoordinator()`

**签名：** `func makeCoordinator() -> Coordinator`<br>
**源码：** [DashboardView.swift:227–227](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L227-L227)

**职责：** 创建 NSMenuDelegate/action target 协调对象。
**结果：** Coordinator。

**流程：** Coordinator(self)。
**状态 / 副作用：** 建立 Coordinator 对 parent 的引用。
**边界：** 父视图值随 updateNSView 更新。
