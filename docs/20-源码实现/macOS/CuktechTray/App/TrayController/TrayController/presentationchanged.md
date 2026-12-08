<a id="sym-traycontroller-traycontroller-presentationchanged-method-sig1"></a>
# `TrayController.presentationChanged(_:)`

**签名：** `@objc private func presentationChanged(_ notification: Notification)`<br>
**源码：** [TrayController.swift:433–435](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L433-L435)

**职责：** 面板可见/激活变化时同步 snapshot。

**流程：** PanelModel.isPresenting 且 model.snapshot 与当前快照不同才赋值。
**状态 / 副作用：** 可能发布 panel model snapshot。
**边界：** 不在呈现时不发布。
