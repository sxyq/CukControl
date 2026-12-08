<a id="sym-traydevices-traycontroller-renameactivedevice-method-sig1"></a>
# `TrayController.renameActiveDevice()`

**签名：** `@objc func renameActiveDevice()`<br>
**源码：** [TrayDevices.swift:74–97](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L74-L97)

**职责：** 弹出 NSAlert 收集名称，裁剪首尾空白并保存。
**状态 / 副作用：** 源码可见写入/调用：guard let device = activeDevice else { return }；let alert = NSAlert()；alert.messageText = &quot;改名 · \(device.profile.shortLabel)&quot
**边界：** guard let device = activeDevice else { return }；guard alert.runModal() == .alertFirstButtonReturn else { return }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L74–L97 顺序：<code>@objc func renameActiveDevice() {"]
    N1["guard let device = activeDevice else { return }"]
    N2["panel.close()"]
    N3["…"]
    N4["} catch {"]
    N5["panel.model.error = &quot"]
    N6["保存设备名称失败：\(error.localizedDescription)&quot"]
    N7["</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 相关实现
- 被调者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)
- 被调者：[TrayController.storeProfile(_:select:)](storeprofile-select.md#sym-traydevices-traycontroller-storeprofile-select-method-sig1)
- 被调者：[TrayController.updateSettingsConnection(_:)](updatesettingsconnection.md#sym-traydevices-traycontroller-updatesettingsconnection-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.showSelection()"]
    THIS --> N0
    N1["TrayController.storeProfile(_:select:)"]
    THIS --> N1
    N2["TrayController.updateSettingsConnection(_:)"]
    THIS --> N2
    THIS["TrayController.renameActiveDevice()"]
```
