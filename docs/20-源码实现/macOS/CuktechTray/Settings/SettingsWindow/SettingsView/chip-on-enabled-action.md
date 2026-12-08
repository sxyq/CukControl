<a id="sym-settingswindow-settingsview-chip-on-enabled-action-method-sig1"></a>
# `SettingsView.chip(_:on:enabled:action:)`

**签名：** `private func chip(_ title: String, on: Bool, enabled: Bool, action: @escaping () -> Void) -> some View`<br>
**源码：** [SettingsWindow.swift:345–367](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L345-L367)

**职责：** 构建可复用的选择芯片外观，并把 action 交给 Button。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [button-action-action](chip-on-enabled-action/closures/button-action-action.md#sym-settingswindow-settingsview-chip-on-enabled-action-closure-button-action-action-closure-sig1)

## 相关实现
- 调用者：[SettingsView.miscSection](miscsection.md#sym-settingswindow-settingsview-miscsection-getter-sig1)
- 调用者：[SettingsView.powerSection](powersection.md#sym-settingswindow-settingsview-powersection-getter-sig1)
- 调用者：[SettingsView.screenSection](screensection.md#sym-settingswindow-settingsview-screensection-getter-sig1)
- 被调者：[SettingsView.chip(_:on:enabled:action:).closure@button-action-action](chip-on-enabled-action/closures/button-action-action.md#sym-settingswindow-settingsview-chip-on-enabled-action-closure-button-action-action-closure-sig1)

```mermaid
flowchart LR
    N0["SettingsView.miscSection"]
    N0 --> THIS
    N1["SettingsView.powerSection"]
    N1 --> THIS
    N2["SettingsView.screenSection"]
    N2 --> THIS
    THIS["SettingsView.chip(_:on:enabled:action:)"]
```
