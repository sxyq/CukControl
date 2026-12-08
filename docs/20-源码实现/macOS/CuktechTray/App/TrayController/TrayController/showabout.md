<a id="sym-traycontroller-traycontroller-showabout-method-sig1"></a>
# `TrayController.showAbout()`

**签名：** `@objc private func showAbout()`<br>
**源码：** [TrayController.swift:607–609](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L607-L609)

**职责：** 从托盘打开 About。

**流程：** AboutController.shared.show。
**状态 / 副作用：** 显示窗口。
**边界：** controller 单例持有窗口。
**并发：** 主线程。
