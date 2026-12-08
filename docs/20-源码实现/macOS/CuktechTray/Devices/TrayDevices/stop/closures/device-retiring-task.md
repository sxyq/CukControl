<a id="sym-traydevices-traycontroller-stop-closure-device-retiring-task-closure-sig1"></a>
# `device retiring task`

**源码：** [TrayDevices.swift:214–218](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L214-L218)
**触发：** stop 在存在 session 时创建并保存 device.retiring 后开始。<br>
**行为：** 按序等待旧退役任务、停止当前 DeviceSession，再等待其连接 Task 结束。
**捕获：** 捕获 retiring、session、connection。
