<a id="sym-traydevices-traycontroller-showwizardifneeded-method-sig1"></a>
# `TrayController.showWizardIfNeeded()`

**签名：** `func showWizardIfNeeded()`<br>
**源码：** [TrayDevices.swift:130–132](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L130-L132)

**职责：** 无配置设备时启动新增配对向导。

**流程：** 源码 L130–L132 顺序：<code>func showWizardIfNeeded() {；if settings.devices.isEmpty { showWizard(for: nil) }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** if settings.devices.isEmpty { showWizard(for: nil) }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 相关实现
- 被调者：[TrayController.showWizard(for:)](showwizard-for.md#sym-traydevices-traycontroller-showwizard-for-method-sig1)
