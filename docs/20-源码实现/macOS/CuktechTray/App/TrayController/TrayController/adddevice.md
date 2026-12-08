<a id="sym-traycontroller-traycontroller-adddevice-method-sig1"></a>
# `TrayController.addDevice()`

**签名：** `@objc private func addDevice()`<br>
**源码：** [TrayController.swift:438–438](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L438-L438)

**职责：** 启动新设备配对。

**流程：** showWizard(for: nil)。
**状态 / 副作用：** 打开向导。
**边界：** target nil 表示添加设备。
**并发：** 主线程。

## 相关实现
- 调用者：[TrayController.wirePanel()](wirepanel.md#sym-traycontroller-traycontroller-wirepanel-method-sig1)

**需求：** [R-04](../../../../../../10-需求/产品需求索引.md)
