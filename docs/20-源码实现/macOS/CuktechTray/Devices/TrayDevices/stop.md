<a id="sym-traydevices-traycontroller-stop-method-sig1"></a>
# `TrayController.stop(_:)`

**签名：** `func stop(_ device: TrayDevice)`<br>
**源码：** [TrayDevices.swift:207–227](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L207-L227)

**职责：** 取消连接、串行停止会话并重置快照/历史/采集状态。
**状态 / 副作用：** 源码可见写入/调用：if let session = device.session {；device.session = nil；let connection = device.connection
**边界：** if let session = device.session {
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["清除 session 并取消 connection"]
    N1["retiring Task 按序等待前一退役、session.stop 和 connection"]
    N2["重置 snapshot/history/busy/error/feedback，更新设置连接"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [device-retiring-task](stop/closures/device-retiring-task.md#sym-traydevices-traycontroller-stop-closure-device-retiring-task-closure-sig1)

## 相关实现
- 调用者：[TrayController.forgetActiveDevice()](forgetactivedevice.md#sym-traydevices-traycontroller-forgetactivedevice-method-sig1)
- 调用者：[TrayController.showWizard(for:)](showwizard-for.md#sym-traydevices-traycontroller-showwizard-for-method-sig1)
- 调用者：[TrayController.toggleActiveDevice()](toggleactivedevice.md#sym-traydevices-traycontroller-toggleactivedevice-method-sig1)
- 被调者：[TrayController.stop(_:).closure@device-retiring-task](stop/closures/device-retiring-task.md#sym-traydevices-traycontroller-stop-closure-device-retiring-task-closure-sig1)
- 被调者：[TrayController.updateSettingsConnection(_:)](updatesettingsconnection.md#sym-traydevices-traycontroller-updatesettingsconnection-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.forgetActiveDevice()"]
    N0 --> THIS
    N1["TrayController.showWizard(for:)"]
    N1 --> THIS
    N2["TrayController.toggleActiveDevice()"]
    N2 --> THIS
    N3["TrayController.updateSettingsConnection(_:)"]
    THIS --> N3
    THIS["TrayController.stop(_:)"]
```

**需求：** [R-04](../../../../../10-需求/产品需求索引.md)
