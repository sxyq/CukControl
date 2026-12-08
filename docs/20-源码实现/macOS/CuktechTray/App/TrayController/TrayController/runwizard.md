<a id="sym-traycontroller-traycontroller-runwizard-method-sig1"></a>
# `TrayController.runWizard()`

**签名：** `@objc private func runWizard()`<br>
**源码：** [TrayController.swift:437–437](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L437-L437)

**职责：** 对当前设备重配。

**流程：** showWizard(for: activeDevice)。
**状态 / 副作用：** 打开配对窗口。
**边界：** 活动设备 nil 时参数为 nil，转为添加流程。
**并发：** 主线程。

## 相关实现
- 调用者：[TrayController.wirePanel()](wirepanel.md#sym-traycontroller-traycontroller-wirepanel-method-sig1)
