<a id="sym-traycontroller-traycontroller-togglemenudevice-method-sig1"></a>
# `TrayController.toggleMenuDevice()`

**签名：** `@objc private func toggleMenuDevice()`<br>
**源码：** [TrayController.swift:348–348](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L348-L348)

**职责：** 菜单项代理当前设备启停。

**流程：** 调用 toggleActiveDevice。
**状态 / 副作用：** 保存启用标记并启停 session。
**边界：** 无 active device 时无动作。
