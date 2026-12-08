<a id="sym-traydevices-traycontroller-showselection-method-sig1"></a>
# `TrayController.showSelection()`

**签名：** `private func showSelection()`<br>
**源码：** [TrayDevices.swift:257–271](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L257-L271)

**职责：** 把活动设备快照、错误、忙碌和采集状态同步到 PanelModel。
**状态 / 副作用：** 源码可见写入/调用：let model = panel.model, device = activeDevice；model.device = device；model.deviceAddress = device?.profile.id ?? &quot;&quot
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L257–L271 顺序：<code>private func showSelection() {"]
    N1["let model = panel.model, device = activeDevice"]
    N2["model.device = device"]
    N3["…"]
    N4["updateTitle()"]
    N5["refreshMenuStatus()</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[TrayController.forgetActiveDevice()](forgetactivedevice.md#sym-traydevices-traycontroller-forgetactivedevice-method-sig1)
- 调用者：[TrayController.loadDevices()](loaddevices.md#sym-traydevices-traycontroller-loaddevices-method-sig1)
- 调用者：[TrayController.renameActiveDevice()](renameactivedevice.md#sym-traydevices-traycontroller-renameactivedevice-method-sig1)
- 调用者：[TrayController.selectDevice(_:)](selectdevice.md#sym-traydevices-traycontroller-selectdevice-method-sig1)
- 调用者：[TrayController.showWizard(for:)](showwizard-for.md#sym-traydevices-traycontroller-showwizard-for-method-sig1)
- 调用者：[TrayController.toggleActiveDevice()](toggleactivedevice.md#sym-traydevices-traycontroller-toggleactivedevice-method-sig1)
- 被调者：[TrayController.publishChoices()](publishchoices.md#sym-traydevices-traycontroller-publishchoices-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.forgetActiveDevice()"]
    N0 --> THIS
    N1["TrayController.loadDevices()"]
    N1 --> THIS
    N2["TrayController.renameActiveDevice()"]
    N2 --> THIS
    N3["TrayController.selectDevice(_:)"]
    N3 --> THIS
    N4["TrayController.showWizard(for:)"]
    N4 --> THIS
    N5["TrayController.toggleActiveDevice()"]
    N5 --> THIS
    N6["TrayController.publishChoices()"]
    THIS --> N6
    THIS["TrayController.showSelection()"]
```
