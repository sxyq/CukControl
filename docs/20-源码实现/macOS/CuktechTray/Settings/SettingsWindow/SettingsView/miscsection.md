<a id="sym-settingswindow-settingsview-miscsection-getter-sig1"></a>
# `SettingsView.miscSection`

**签名：** `private var miscSection: some View { get }`<br>
**源码：** [SettingsWindow.swift:305–320](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L305-L320)

**职责：** 提供中文和 English 屏幕语言切换。
**状态 / 副作用：** 源码可见写入/调用：model.setLanguage(1)；model.setLanguage(0)
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [section](miscsection/closures/section.md#sym-settingswindow-settingsview-miscsection-closure-section-closure-sig1)

## 相关实现
- 被调者：[SettingsView.chip(_:on:enabled:action:)](chip-on-enabled-action.md#sym-settingswindow-settingsview-chip-on-enabled-action-method-sig1)
- 被调者：[SettingsView.miscSection.closure@section](miscsection/closures/section.md#sym-settingswindow-settingsview-miscsection-closure-section-closure-sig1)
- 被调者：[SettingsView.section](section.md#sym-settingswindow-settingsview-section-method-sig1)

```mermaid
flowchart LR
    N0["SettingsView.chip(_:on:enabled:action:)"]
    THIS --> N0
    N1["SettingsView.section"]
    THIS --> N1
    THIS["SettingsView.miscSection"]
```
