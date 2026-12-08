<a id="sym-traycontroller-traycontroller-quit-method-sig1"></a>
# `TrayController.quit()`

**签名：** `@objc private func quit()`<br>
**源码：** [TrayController.swift:611–613](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L611-L613)

**职责：** 请求应用退出。

**流程：** NSApp.terminate(nil)。
**状态 / 副作用：** 触发 shutdown 生命周期。
**边界：** 清理在 AppDelegate 委托中进行。
