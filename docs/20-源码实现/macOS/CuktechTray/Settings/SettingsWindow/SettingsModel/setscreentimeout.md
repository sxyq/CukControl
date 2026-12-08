<a id="sym-settingswindow-settingsmodel-setscreentimeout-method-sig1"></a>
# `SettingsModel.setScreenTimeout(_:)`

**签名：** `func setScreenTimeout(_ v: Int)`<br>
**源码：** [SettingsWindow.swift:57–60](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L57-L60)

**职责：** 先更新本机 settings.screenTimeout，再发送对应设备写入动作。
**状态 / 副作用：** 源码可见写入/调用：settings.screenTimeout = v
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L57–L60 顺序：<code>func setScreenTimeout(_ v: Int) {"]
    N1["settings.screenTimeout = v"]
    N2["onAction?(.screenTimeout(v))</code>"]
    N0 --> N1
    N1 --> N2
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
