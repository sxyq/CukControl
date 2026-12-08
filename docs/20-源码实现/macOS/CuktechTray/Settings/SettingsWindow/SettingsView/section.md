<a id="sym-settingswindow-settingsview-section-method-sig1"></a>
# `SettingsView.section`

**签名：** `private func section<C: View>(_ title: String, subtitle: String? = nil, @ViewBuilder content: () -> C) -> some View`<br>
**源码：** [SettingsWindow.swift:201–223](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L201-L223)

**职责：** 复用卡片布局，呈现标题、副标题和调用方提供的控件内容。
**状态 / 副作用：** 源码可见写入/调用：private func section&lt;C: View&gt;(_ title: String, subtitle: String? = nil,
**边界：** if let subtitle {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [vstack-alignment-leading-spacing-9](section/closures/vstack-alignment-leading-spacing-9.md#sym-settingswindow-settingsview-section-closure-vstack-alignment-leading-spacing-9-closure-sig1)

## 相关实现
- 调用者：[SettingsView.body](body.md#sym-settingswindow-settingsview-body-getter-sig1)
- 调用者：[SettingsView.miscSection](miscsection.md#sym-settingswindow-settingsview-miscsection-getter-sig1)
- 调用者：[SettingsView.powerSection](powersection.md#sym-settingswindow-settingsview-powersection-getter-sig1)
- 调用者：[SettingsView.screenSection](screensection.md#sym-settingswindow-settingsview-screensection-getter-sig1)
- 调用者：[SettingsView.timerSection](timersection.md#sym-settingswindow-settingsview-timersection-getter-sig1)
- 被调者：[SettingsView.section.closure@vstack-alignment-leading-spacing-9](section/closures/vstack-alignment-leading-spacing-9.md#sym-settingswindow-settingsview-section-closure-vstack-alignment-leading-spacing-9-closure-sig1)

```mermaid
flowchart LR
    N0["SettingsView.body"]
    N0 --> THIS
    N1["SettingsView.miscSection"]
    N1 --> THIS
    N2["SettingsView.powerSection"]
    N2 --> THIS
    N3["SettingsView.screenSection"]
    N3 --> THIS
    N4["SettingsView.timerSection"]
    N4 --> THIS
    THIS["SettingsView.section"]
```
