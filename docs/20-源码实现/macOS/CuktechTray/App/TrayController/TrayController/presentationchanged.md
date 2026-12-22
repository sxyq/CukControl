<a id="sym-traycontroller-traycontroller-presentationchanged-method-sig1"></a>
# `TrayController.presentationChanged(_:)`

**签名：** `@objc private func presentationChanged(_ notification: Notification)`<br>
**源码：** [TrayController.swift:433–435](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L433-L435)

**职责：** 面板可见/激活变化时同步 snapshot。

**流程：** 仅当 `model.hasVisiblePanel` 且面板快照与当前设备快照不同时赋值。
**状态 / 副作用：** 可能发布 panel model snapshot。
**边界：** 没有可见面板时不发布。
