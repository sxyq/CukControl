<a id="sym-traydevices-traycontroller-publishchoices-method-sig1"></a>
# `TrayController.publishChoices()`

**签名：** `private func publishChoices()`<br>
**源码：** [TrayDevices.swift:251–255](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L251-L255)

**职责：** 按设置顺序生成连接状态选项并发布给 PanelModel。
**状态 / 副作用：** 源码可见写入/调用：panel.model.devices = settings.devices.compactMap { profile in
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L251–L255 顺序：<code>private func publishChoices() {"]
    N1["panel.model.devices = settings.devices.compactMap { profile in"]
    N2["devices[profile.id].map { DeviceChoice(profile: $0.profile, connected: $0.snapshot.connected) }</code>"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [panel-model-devices-settings-devices-compactmap](publishchoices/closures/panel-model-devices-settings-devices-compactmap.md#sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-sig1)

## 相关实现
- 调用者：[TrayController.apply(_:to:)](apply-to.md#sym-traydevices-traycontroller-apply-to-method-sig1)
- 调用者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)
- 被调者：[TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap](publishchoices/closures/panel-model-devices-settings-devices-compactmap.md#sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.apply(_:to:)"]
    N0 --> THIS
    N1["TrayController.showSelection()"]
    N1 --> THIS
    THIS["TrayController.publishChoices()"]
```
