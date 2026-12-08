<a id="sym-traycontroller-traycontroller-statusitemclicked-method-sig1"></a>
# `TrayController.statusItemClicked()`

**签名：** `@objc private func statusItemClicked()`<br>
**源码：** [TrayController.swift:298–313](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L298-L313)

**职责：** 分派状态栏主键/次键点击。

**流程：** 右键或 Control-click 时收面板、刷新设备菜单、临时挂菜单并 performClick 后摘除；否则切换 panel。
**状态 / 副作用：** 显示菜单或面板。
**边界：** 无 event 按左键路径。

## 相关实现
- 被调者：[TrayController.refreshDeviceMenu()](refreshdevicemenu.md#sym-traycontroller-traycontroller-refreshdevicemenu-method-sig1)
