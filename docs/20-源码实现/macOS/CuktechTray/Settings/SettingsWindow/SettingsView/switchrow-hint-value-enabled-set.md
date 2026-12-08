<a id="sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-method-sig1"></a>
# `SettingsView.switchRow(_:hint:value:enabled:set:)`

**签名：** `private func switchRow(_ title: String, hint: String, value: Bool?, enabled: Bool, set: @escaping (Bool) -> Void) -> some View`<br>
**源码：** [SettingsWindow.swift:324–343](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L324-L343)

**职责：** 把可选 Bool 渲染为标题、状态说明和 Toggle；nil 代表设备值未读到。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [hstack-spacing-6](switchrow-hint-value-enabled-set/closures/hstack-spacing-6.md#sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-closure-hstack-spacing-6-closure-sig1)

## 相关实现
- 调用者：[SettingsView.powerSection](powersection.md#sym-settingswindow-settingsview-powersection-getter-sig1)
- 调用者：[SettingsView.screenSection](screensection.md#sym-settingswindow-settingsview-screensection-getter-sig1)
- 被调者：[SettingsView.switchRow(_:hint:value:enabled:set:).closure@hstack-spacing-6](switchrow-hint-value-enabled-set/closures/hstack-spacing-6.md#sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-closure-hstack-spacing-6-closure-sig1)

```mermaid
flowchart LR
    N0["SettingsView.powerSection"]
    N0 --> THIS
    N1["SettingsView.screenSection"]
    N1 --> THIS
    THIS["SettingsView.switchRow(_:hint:value:enabled:set:)"]
```
