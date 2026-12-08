<a id="sym-traycontroller-traycontroller-showdashboard-method-sig1"></a>
# `TrayController.showDashboard()`

**签名：** `@objc private func showDashboard()`<br>
**源码：** [TrayController.swift:354–357](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L354-L357)

**职责：** 从托盘打开主监测窗口。

**流程：** 关 panel，再调用 onShowDashboard。
**状态 / 副作用：** 关闭浮层并展示窗口。
**边界：** callback nil 时无窗口动作。
**并发：** 主线程。
