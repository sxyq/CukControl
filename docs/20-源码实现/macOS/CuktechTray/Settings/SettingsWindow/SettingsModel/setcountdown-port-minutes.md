<a id="sym-settingswindow-settingsmodel-setcountdown-port-minutes-method-sig1"></a>
# `SettingsModel.setCountdown(port:minutes:)`

**签名：** `func setCountdown(port: Int, minutes: Int)`<br>
**源码：** [SettingsWindow.swift:91–94](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L91-L94)

**职责：** 端口在1至4时更新对应倒计时槽位；随后发出写入动作。
**状态 / 副作用：** 源码可见写入/调用：if port &gt;= 1 &amp;&amp; port &lt;= 4 { settings.countdowns[port - 1] = minutes }
**边界：** if port &gt;= 1 &amp;&amp; port &lt;= 4 { settings.countdowns[port - 1] = minutes }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L91–L94 顺序：<code>func setCountdown(port: Int, minutes: Int) {"]
    N1["if port &gt"]
    N2["= 1 &amp"]
    N3["&amp"]
    N4["port &lt"]
    N5["= 4 { settings.countdowns[port - 1] = minutes }"]
    N6["onAction?(.countdown(port: port, minutes: minutes))</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
