<a id="sym-traydevices-traycontroller-forgetactivedevice-method-sig1"></a>
# `TrayController.forgetActiveDevice()`

**签名：** `@objc func forgetActiveDevice()`<br>
**源码：** [TrayDevices.swift:99–128](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L99-L128)

**职责：** 确认后删除设备及规则；空设备列表时清旧版凭据；停止会话并刷新选择。
**状态 / 副作用：** 源码可见写入/调用：guard let device = activeDevice else { return }；let id = device.profile.id；let alert = NSAlert()
**边界：** guard let device = activeDevice else { return }；guard alert.runModal() == .alertSecondButtonReturn else { return }；if $0.devices.isEmpty {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["弹出确认"]
    N1["保存时移除设备、时钟规则和必要的旧版凭据"]
    N2["调用 schedule/settings 清理"]
    N3["停止会话、删除运行字典项并刷新"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [try-savesettings](forgetactivedevice/closures/try-savesettings.md#sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-sig1)

## 相关实现
- 被调者：[TrayController.forgetActiveDevice().closure@try-savesettings](forgetactivedevice/closures/try-savesettings.md#sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-sig1)
- 被调者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)
- 被调者：[TrayController.stop(_:)](stop.md#sym-traydevices-traycontroller-stop-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.showSelection()"]
    THIS --> N0
    N1["TrayController.stop(_:)"]
    THIS --> N1
    THIS["TrayController.forgetActiveDevice()"]
```
