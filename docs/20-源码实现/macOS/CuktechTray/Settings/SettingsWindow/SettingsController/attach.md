<a id="sym-settingswindow-settingscontroller-attach-method-sig1"></a>
# `SettingsController.attach(_:)`

**签名：** `private func attach(_ device: TrayDevice?)`<br>
**源码：** [SettingsWindow.swift:488–504](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L488-L504)

**职责：** 绑定设备/会话；身份变化或断连时递增 bindingID 并清空旧设备设置状态。
**状态 / 副作用：** 源码可见写入/调用：let id = device?.profile.id；let nextSession = device?.session；let label = device?.profile.label ?? &quot;未选择设备&quot
**边界：** if model.deviceAddress != id || session !== nextSession || (model.connected &amp;&amp; !connected) {；if model.deviceLabel != label { model.deviceLabel = label }；if model.connected != connected { model.connected = connected }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["提取 id/session/label/connected"]
    N1["设备身份变更或在线转离线时递增 bindingID、替换会话并重置设置/错误/loading/busy"]
    N2["最后更新 label/connected"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[SettingsController.detachDevice(_:)](detachdevice.md#sym-settingswindow-settingscontroller-detachdevice-method-sig1)
- 调用者：[SettingsController.show(panelModel:device:schedule:)](show-panelmodel-device-schedule.md#sym-settingswindow-settingscontroller-show-panelmodel-device-schedule-method-sig1)
- 调用者：[SettingsController.updateConnection(_:)](updateconnection.md#sym-settingswindow-settingscontroller-updateconnection-method-sig1)

```mermaid
flowchart LR
    N0["SettingsController.detachDevice(_:)"]
    N0 --> THIS
    N1["SettingsController.show(panelModel:device:schedule:)"]
    N1 --> THIS
    N2["SettingsController.updateConnection(_:)"]
    N2 --> THIS
    THIS["SettingsController.attach(_:)"]
```
