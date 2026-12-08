<a id="sym-settingswindow-settingsmodel-reload-method-sig1"></a>
# `SettingsModel.reload()`

**签名：** `func reload()`<br>
**源码：** [SettingsWindow.swift:47–52](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L47-L52)

**职责：** 阻止并发重复读取，置 loading、清 error，再由 onAction 发出 reload。
**状态 / 副作用：** 源码可见写入/调用：loading = true；error = nil
**边界：** guard !loading else { return }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L47–L52 顺序：<code>func reload() {"]
    N1["guard !loading else { return }"]
    N2["loading = true"]
    N3["error = nil"]
    N4["onAction?(.reload)</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
