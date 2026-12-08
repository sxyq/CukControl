<a id="sym-traydevices-traycontroller-boot-method-sig1"></a>
# `TrayController.boot(_:)`

**签名：** `private func boot(_ device: TrayDevice)`<br>
**源码：** [TrayDevices.swift:166–205](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L166-L205)

**职责：** 验证凭据，创建 DeviceSession，等待旧任务退出后安装回调并启动。
**状态 / 副作用：** 源码可见写入/调用：let profile = device.profile；guard profile.enabled, let mac = profile.macBytes, let token = profile.tokenBytes else {；device.snapshot.status = profile.enabled ? &quot;配对凭据无效&quot; : &quot;已停用&quot
**边界：** guard profile.enabled, let mac = profile.macBytes, let token = profile.tokenBytes else {；guard !Task.isCancelled, device?.session === session else { return }；guard let self, let device, let session, device.session === session else { return }
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["验证 enabled/MAC/token"]
    N1["构造 DeviceSession"]
    N2["MainActor Task 等待 retiring 并核对身份"]
    N3["安装 snapshot/peripheral/log handler 和 poll interval"]
    N4["调用 start 并同步设置连接"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [device-connection-task](boot/closures/device-connection-task.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-sig1)

## 相关实现
- 调用者：[TrayController.loadDevices()](loaddevices.md#sym-traydevices-traycontroller-loaddevices-method-sig1)
- 调用者：[TrayController.showWizard(for:)](showwizard-for.md#sym-traydevices-traycontroller-showwizard-for-method-sig1)
- 调用者：[TrayController.toggleActiveDevice()](toggleactivedevice.md#sym-traydevices-traycontroller-toggleactivedevice-method-sig1)
- 被调者：[TrayController.apply(_:to:)](apply-to.md#sym-traydevices-traycontroller-apply-to-method-sig1)
- 被调者：[TrayController.boot(_:).closure@device-connection-task](boot/closures/device-connection-task.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-sig1)
- 被调者：[TrayController.storeProfile(_:select:)](storeprofile-select.md#sym-traydevices-traycontroller-storeprofile-select-method-sig1)
- 被调者：[TrayController.updateSettingsConnection(_:)](updatesettingsconnection.md#sym-traydevices-traycontroller-updatesettingsconnection-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.loadDevices()"]
    N0 --> THIS
    N1["TrayController.showWizard(for:)"]
    N1 --> THIS
    N2["TrayController.toggleActiveDevice()"]
    N2 --> THIS
    N3["TrayController.apply(_:to:)"]
    THIS --> N3
    N4["TrayController.storeProfile(_:select:)"]
    THIS --> N4
    N5["TrayController.updateSettingsConnection(_:)"]
    THIS --> N5
    THIS["TrayController.boot(_:)"]
```

**需求：** [R-04](../../../../../10-需求/产品需求索引.md)
