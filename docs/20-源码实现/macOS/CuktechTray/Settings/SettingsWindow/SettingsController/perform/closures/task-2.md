<a id="sym-settingswindow-settingscontroller-perform-closure-task-closure-sig2"></a>
# `task`

**源码：** [SettingsWindow.swift:580–612](../../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L580-L612)
**触发：** SettingsController.perform 创建的 MainActor Task 执行。<br>
**行为：** 设备写入任务调用 DeviceSession，记录结果并回读最终状态。
**捕获：** 捕获 session、binding ID、action 与控制器 self。
