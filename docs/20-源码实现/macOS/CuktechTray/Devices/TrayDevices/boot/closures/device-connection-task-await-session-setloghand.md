<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setloghandler-closure-sig1"></a>
# `await session setloghandler`

**源码：** [TrayDevices.swift:201–201](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L201-L201)
**触发：** session 产生一条日志时。<br>
**行为：** 将 BLE 会话日志加上 [ble] 前缀后写入应用日志。
**捕获：** 捕获 log；参数 line。
