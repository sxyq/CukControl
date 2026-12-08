<a id="sym-settingswindow-settingsview-reloadbutton-getter-sig1"></a>
# `SettingsView.reloadButton`

**签名：** `private var reloadButton: some View { get }`<br>
**源码：** [SettingsWindow.swift:188–196](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L188-L196)

**职责：** 提供重新读取动作；断连、忙碌或读取中时禁用。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
[简单闭包锚点](reloadbutton/closures.md)

## 相关实现
- 被调者：[SettingsView.reloadButton.closure@button](reloadbutton/closures.md#sym-settingswindow-settingsview-reloadbutton-closure-button-closure-sig1)
- 被调者：[SettingsView.reloadButton.closure@button-model-reload-label](reloadbutton/closures.md#sym-settingswindow-settingsview-reloadbutton-closure-button-model-reload-label-closure-sig1)
