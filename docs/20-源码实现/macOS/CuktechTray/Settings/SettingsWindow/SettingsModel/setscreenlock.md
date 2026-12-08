<a id="sym-settingswindow-settingsmodel-setscreenlock-method-sig1"></a>
# `SettingsModel.setScreenLock(_:)`

**签名：** `func setScreenLock(_ on: Bool)`<br>
**源码：** [SettingsWindow.swift:67–70](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L67-L70)

**职责：** 先更新本机 settings.screenLock，再发送设备写入动作。
**状态 / 副作用：** 源码可见写入/调用：settings.screenLock = on
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L67–L70 顺序：<code>func setScreenLock(_ on: Bool) {"]
    N1["settings.screenLock = on"]
    N2["onAction?(.screenLock(on))</code>"]
    N0 --> N1
    N1 --> N2
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
