<a id="sym-traydevices-traycontroller-selectdevice-method-sig1"></a>
# `TrayController.selectDevice(_:)`

**签名：** `func selectDevice(_ id: String)`<br>
**源码：** [TrayDevices.swift:50–58](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L50-L58)

**职责：** 验证目标存在且非当前选择，持久化所选 ID 后刷新展示。
**状态 / 副作用：** 源码可见写入/调用：try saveSettings { $0.selectedDevice = id }；panel.model.error = &quot;保存选定设备失败：\(error.localizedDescription)&quot
**边界：** guard devices[id] != nil, settings.selectedDevice != id else { return }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L50–L58 顺序：<code>func selectDevice(_ id: String) {"]
    N1["guard devices[id] != nil, settings.selectedDevice != id else { return }"]
    N2["do {"]
    N3["…"]
    N4["} catch {"]
    N5["panel.model.error = &quot"]
    N6["保存选定设备失败：\(error.localizedDescription)&quot"]
    N7["</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 闭包
- [try-savesettings](selectdevice/closures/try-savesettings.md#sym-traydevices-traycontroller-selectdevice-closure-try-savesettings-closure-sig1)

## 相关实现
- 被调者：[TrayController.selectDevice(_:).closure@try-savesettings](selectdevice/closures/try-savesettings.md#sym-traydevices-traycontroller-selectdevice-closure-try-savesettings-closure-sig1)
- 被调者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)

**需求：** [R-04](../../../../../10-需求/产品需求索引.md)
