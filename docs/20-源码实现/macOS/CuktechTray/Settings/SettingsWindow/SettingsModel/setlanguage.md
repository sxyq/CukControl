<a id="sym-settingswindow-settingsmodel-setlanguage-method-sig1"></a>
# `SettingsModel.setLanguage(_:)`

**签名：** `func setLanguage(_ v: Int)`<br>
**源码：** [SettingsWindow.swift:77–80](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L77-L80)

**职责：** 先更新本机 settings.language，再发送设备写入动作。
**状态 / 副作用：** 源码可见写入/调用：settings.language = v
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L77–L80 顺序：<code>func setLanguage(_ v: Int) {"]
    N1["settings.language = v"]
    N2["onAction?(.language(v))</code>"]
    N0 --> N1
    N1 --> N2
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
