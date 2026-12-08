<a id="sym-settingswindow-settingsview-statusline-getter-sig1"></a>
# `SettingsView.statusLine`

**签名：** `private var statusLine: some View { get }`<br>
**源码：** [SettingsWindow.swift:421–447](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L421-L447)

**职责：** 依据错误、连接、忙碌/读取、设置缺失或已读数量显示对应提示。
**状态 / 副作用：** 源码可见写入/调用：if let err = model.error {
**边界：** if let err = model.error {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [hstack-spacing-5](statusline/closures/hstack-spacing-5.md#sym-settingswindow-settingsview-statusline-closure-hstack-spacing-5-closure-sig1)

## 相关实现
- 被调者：[SettingsView.statusLine.closure@hstack-spacing-5](statusline/closures/hstack-spacing-5.md#sym-settingswindow-settingsview-statusline-closure-hstack-spacing-5-closure-sig1)
