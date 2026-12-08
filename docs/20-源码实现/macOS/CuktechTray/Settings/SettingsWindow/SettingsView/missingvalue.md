<a id="sym-settingswindow-settingsview-missingvalue-getter-sig1"></a>
# `SettingsView.missingValue`

**签名：** `private var missingValue: String { get }`<br>
**源码：** [SettingsWindow.swift:415–418](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L415-L418)

**职责：** 未连接返回“—”；连接后按 loading 返回“读取中…”或“暂未读到”。
**结果：** String；不抛错。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** if !model.connected { return &quot;—&quot; }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L415–L418 顺序：<code>private var missingValue: String {"]
    N1["if !model.connected { return &quot"]
    N2["—&quot"]
    N3["}"]
    N4["return model.loading ? &quot"]
    N5["读取中…&quot"]
    N6[": &quot"]
    N7["暂未读到&quot"]
    N8["</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
```
