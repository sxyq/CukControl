<a id="sym-settingswindow-settingscontroller-perform-closure-task-closure-sig1"></a>
# `task`

**源码：** [SettingsWindow.swift:569–574](../../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L569-L574)
**触发：** SettingsController.perform 创建的 MainActor Task 执行。<br>
**行为：** reload 任务异步回读设置，并丢弃过期设备绑定结果。
**捕获：** 捕获 session、binding ID、action 与控制器 self。
