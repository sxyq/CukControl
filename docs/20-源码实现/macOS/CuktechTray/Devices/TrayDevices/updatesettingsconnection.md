<a id="sym-traydevices-traycontroller-updatesettingsconnection-method-sig1"></a>
# `TrayController.updateSettingsConnection(_:)`

**签名：** `private func updateSettingsConnection(_ device: TrayDevice)`<br>
**源码：** [TrayDevices.swift:273–275](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L273-L275)

**职责：** 将设备连接变化交给 SettingsController 更新绑定。

**流程：** 源码 L273–L275 顺序：<code>private func updateSettingsConnection(_ device: TrayDevice) {；SettingsController.shared.updateConnection(device)</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 相关实现
- 调用者：[TrayController.apply(_:to:)](apply-to.md#sym-traydevices-traycontroller-apply-to-method-sig1)
- 调用者：[TrayController.boot(_:)](boot.md#sym-traydevices-traycontroller-boot-method-sig1)
- 调用者：[TrayController.renameActiveDevice()](renameactivedevice.md#sym-traydevices-traycontroller-renameactivedevice-method-sig1)
- 调用者：[TrayController.stop(_:)](stop.md#sym-traydevices-traycontroller-stop-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.apply(_:to:)"]
    N0 --> THIS
    N1["TrayController.boot(_:)"]
    N1 --> THIS
    N2["TrayController.renameActiveDevice()"]
    N2 --> THIS
    N3["TrayController.stop(_:)"]
    N3 --> THIS
    THIS["TrayController.updateSettingsConnection(_:)"]
```
