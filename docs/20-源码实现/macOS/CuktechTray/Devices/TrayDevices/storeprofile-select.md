<a id="sym-traydevices-traycontroller-storeprofile-select-method-sig1"></a>
# `TrayController.storeProfile(_:select:)`

**签名：** `private func storeProfile(_ profile: DeviceProfile, select: Bool) throws`<br>
**源码：** [TrayDevices.swift:155–164](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L155-L164)

**职责：** 按设备 ID 更新或追加 profile，并按需更新 selectedDevice。
**状态 / 副作用：** 源码可见写入/调用：if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；$0.devices[index] = profile；$0.devices.append(profile)
**边界：** if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {；if select { $0.selectedDevice = profile.id }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L155–L164 顺序：<code>private func storeProfile(_ profile: DeviceProfile, select: Bool) throws {"]
    N1["try saveSettings {"]
    N2["if let index = $0.devices.firstIndex(where: { $0.id == profile.id }) {"]
    N3["…"]
    N4["$0.devices.append(profile)"]
    N5["if select { $0.selectedDevice = profile.id }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [try-savesettings](storeprofile-select/closures/try-savesettings.md#sym-traydevices-traycontroller-storeprofile-select-closure-try-savesettings-closure-sig1)

## 相关实现
- 调用者：[TrayController.boot(_:)](boot.md#sym-traydevices-traycontroller-boot-method-sig1)
- 调用者：[TrayController.renameActiveDevice()](renameactivedevice.md#sym-traydevices-traycontroller-renameactivedevice-method-sig1)
- 调用者：[TrayController.showWizard(for:)](showwizard-for.md#sym-traydevices-traycontroller-showwizard-for-method-sig1)
- 调用者：[TrayController.toggleActiveDevice()](toggleactivedevice.md#sym-traydevices-traycontroller-toggleactivedevice-method-sig1)
- 被调者：[TrayController.storeProfile(_:select:).closure@try-savesettings](storeprofile-select/closures/try-savesettings.md#sym-traydevices-traycontroller-storeprofile-select-closure-try-savesettings-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.boot(_:)"]
    N0 --> THIS
    N1["TrayController.renameActiveDevice()"]
    N1 --> THIS
    N2["TrayController.showWizard(for:)"]
    N2 --> THIS
    N3["TrayController.toggleActiveDevice()"]
    N3 --> THIS
    THIS["TrayController.storeProfile(_:select:)"]
```
