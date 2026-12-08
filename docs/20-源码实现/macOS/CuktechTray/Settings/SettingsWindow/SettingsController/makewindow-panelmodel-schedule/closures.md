# `SettingsController.makeWindow(panelModel:schedule:)` 的简单闭包

<a id="sym-settingswindow-settingscontroller-makewindow-panelmodel-schedule-closure-onclose-closure-sig1"></a>
### `onclose`

**源码：** [SettingsWindow.swift:522–524](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L522-L524)
**触发：** SettingsView 关闭回调触发。<br>
**行为：** 关闭回调请求 NSWindow.performClose(nil)。
**捕获：** [weak self] 捕获 SettingsController。
