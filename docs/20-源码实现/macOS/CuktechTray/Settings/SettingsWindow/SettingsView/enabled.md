<a id="sym-settingswindow-settingsview-enabled-getter-sig1"></a>
# `SettingsView.enabled`

**签名：** `private var enabled: Bool { get }`<br>
**源码：** [SettingsWindow.swift:106–106](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L106-L106)

**职责：** 仅当已连接且没有加载/写入时允许设备设置控件交互。
**结果：** Bool；不抛错。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L106–L106 顺序：<code>private var enabled: Bool { model.connected &amp"]
    N1["&amp"]
    N2["!model.busy &amp"]
    N3["&amp"]
    N4["!model.loading }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```
