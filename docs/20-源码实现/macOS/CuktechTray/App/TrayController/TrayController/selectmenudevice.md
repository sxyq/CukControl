<a id="sym-traycontroller-traycontroller-selectmenudevice-method-sig1"></a>
# `TrayController.selectMenuDevice(_:)`

**签名：** `@objc private func selectMenuDevice(_ sender: NSMenuItem)`<br>
**源码：** [TrayController.swift:344–346](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L344-L346)

**职责：** 读取菜单项代表的设备 id 并选择。

**流程：** String 解包后调用 selectDevice。
**状态 / 副作用：** 成功时持久化选择并刷新面板。
**边界：** representedObject 非 String 时忽略。

## 相关实现
- 调用者：[TrayController.refreshDeviceMenu()](refreshdevicemenu.md#sym-traycontroller-traycontroller-refreshdevicemenu-method-sig1)
