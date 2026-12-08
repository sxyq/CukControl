<a id="sym-settingswindow-pickinttarget-pick-method-sig1"></a>
# `PickIntTarget.pick(_:)`

**签名：** `@objc func pick(_ sender: NSMenuItem)`<br>
**源码：** [SettingsWindow.swift:454–456](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L454-L456)

**职责：** 将 representedObject 转为 Int；转换成功才调用 handler。

**流程：** 源码 L454–L456 顺序：<code>@objc func pick(_ sender: NSMenuItem) {；if let v = sender.representedObject as? Int { handler(v) }</code>。
**状态 / 副作用：** 源码可见写入/调用：if let v = sender.representedObject as? Int { handler(v) }
**边界：** if let v = sender.representedObject as? Int { handler(v) }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 相关实现
- 调用者：[SettingsView.popUpCountdown(port:current:)](../SettingsView/popupcountdown-port-current.md#sym-settingswindow-settingsview-popupcountdown-port-current-method-sig1)
