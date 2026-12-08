<a id="sym-traydevices-traycontroller-toggleactivedevice-method-sig1"></a>
# `TrayController.toggleActiveDevice()`

**签名：** `func toggleActiveDevice()`<br>
**源码：** [TrayDevices.swift:60–72](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L60-L72)

**职责：** 切换 profile.enabled，持久化后启动或停止会话。
**状态 / 副作用：** 源码可见写入/调用：guard let device = activeDevice else { return }；var profile = device.profile；device.profile = profile
**边界：** guard let device = activeDevice else { return }；if profile.enabled { boot(device) } else { stop(device) }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L60–L72 顺序：<code>func toggleActiveDevice() {"]
    N1["guard let device = activeDevice else { return }"]
    N2["var profile = device.profile"]
    N3["…"]
    N4["} catch {"]
    N5["panel.model.error = &quot"]
    N6["保存设备状态失败：\(error.localizedDescription)&quot"]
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
- 被调者：[TrayController.boot(_:)](boot.md#sym-traydevices-traycontroller-boot-method-sig1)
- 被调者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)
- 被调者：[TrayController.stop(_:)](stop.md#sym-traydevices-traycontroller-stop-method-sig1)
- 被调者：[TrayController.storeProfile(_:select:)](storeprofile-select.md#sym-traydevices-traycontroller-storeprofile-select-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.boot(_:)"]
    THIS --> N0
    N1["TrayController.showSelection()"]
    THIS --> N1
    N2["TrayController.stop(_:)"]
    THIS --> N2
    N3["TrayController.storeProfile(_:select:)"]
    THIS --> N3
    THIS["TrayController.toggleActiveDevice()"]
```
