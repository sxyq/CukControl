<a id="sym-settingswindow-settingsmodel-setidlescreenoff-method-sig1"></a>
# `SettingsModel.setIdleScreenOff(_:)`

**签名：** `func setIdleScreenOff(_ on: Bool)`<br>
**源码：** [SettingsWindow.swift:62–65](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L62-L65)

**职责：** 先更新本机 settings.idleScreenOff，再发送设备写入动作。
**状态 / 副作用：** 源码可见写入/调用：settings.idleScreenOff = on
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L62–L65 顺序：<code>func setIdleScreenOff(_ on: Bool) {"]
    N1["settings.idleScreenOff = on"]
    N2["onAction?(.idleScreenOff(on))</code>"]
    N0 --> N1
    N1 --> N2
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
