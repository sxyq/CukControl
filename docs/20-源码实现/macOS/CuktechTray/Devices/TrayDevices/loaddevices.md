<a id="sym-traydevices-traycontroller-loaddevices-method-sig1"></a>
# `TrayController.loadDevices()`

**签名：** `func loadDevices()`<br>
**源码：** [TrayDevices.swift:40–48](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L40-L48)

**职责：** 从保存资料创建运行时设备并启动设备，确保默认选择后刷新面板。
**状态 / 副作用：** 源码可见写入/调用：let device = TrayDevice(profile)；devices[profile.id] = device；if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }
**边界：** for profile in settings.devices {；if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L40–L48 顺序：<code>func loadDevices() {"]
    N1["for profile in settings.devices {"]
    N2["let device = TrayDevice(profile)"]
    N3["…"]
    N4["if activeDevice == nil { settings.selectedDevice = settings.devices.first?.id }"]
    N5["showSelection()</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 被调者：[TrayController.boot(_:)](boot.md#sym-traydevices-traycontroller-boot-method-sig1)
- 被调者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.boot(_:)"]
    THIS --> N0
    N1["TrayController.showSelection()"]
    THIS --> N1
    THIS["TrayController.loadDevices()"]
```

**需求：** [R-04](../../../../../10-需求/产品需求索引.md)
