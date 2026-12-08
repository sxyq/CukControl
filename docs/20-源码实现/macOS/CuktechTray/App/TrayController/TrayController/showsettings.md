<a id="sym-traycontroller-traycontroller-showsettings-method-sig1"></a>
# `TrayController.showSettings()`

**签名：** `@objc private func showSettings()`<br>
**源码：** [TrayController.swift:360–363](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L360-L363)

**职责：** 显示活动设备设置窗口。

**流程：** 先关 panel；调用 SettingsController.shared.show(panelModel:device:schedule:)。
**状态 / 副作用：** 打开设备设置窗。
**边界：** activeDevice 可 nil。
**并发：** 主线程窗口操作。

## 相关实现
- 调用者：[TrayController.wirePanel()](wirepanel.md#sym-traycontroller-traycontroller-wirepanel-method-sig1)
