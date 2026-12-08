<a id="sym-settingswindow-settingscontroller-updateconnection-method-sig1"></a>
# `SettingsController.updateConnection(_:)`

**签名：** `func updateConnection(_ device: TrayDevice)`<br>
**源码：** [SettingsWindow.swift:477–482](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L477-L482)

**职责：** 忽略非当前设备；更新当前会话，且仅在连接刚恢复、窗口可见时重读。
**状态 / 副作用：** 源码可见写入/调用：let wasConnected = model.connected
**边界：** guard model.deviceAddress == device.profile.id else { return }；if !wasConnected, model.connected, window?.isVisible == true { model.reload() }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L477–L482 顺序：<code>func updateConnection(_ device: TrayDevice) {"]
    N1["guard model.deviceAddress == device.profile.id else { return }"]
    N2["let wasConnected = model.connected"]
    N3["attach(device)"]
    N4["if !wasConnected, model.connected, window?.isVisible == true { model.reload() }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[SettingsController.attach(_:)](attach.md#sym-settingswindow-settingscontroller-attach-method-sig1)
