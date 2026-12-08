# `SettingsView.popUpCountdown(port:current:)` 的简单闭包

<a id="sym-settingswindow-settingsview-popupcountdown-port-current-closure-let-target-pickinttarget-closure-sig1"></a>
### `let target pickinttarget`

**源码：** [SettingsWindow.swift:401–401](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L401-L401)
**触发：** NSMenuItem 选择后 AppKit 调用 PickIntTarget.pick。<br>
**行为：** 创建 PickIntTarget 回调，使菜单选择的分钟数写回当前端口。
**捕获：** 捕获 model 与当前 port。
