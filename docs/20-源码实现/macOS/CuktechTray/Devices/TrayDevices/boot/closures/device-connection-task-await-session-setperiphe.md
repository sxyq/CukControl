<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setperipheralhandler-closure-sig1"></a>
# `await session setperipheralhandler`

**源码：** [TrayDevices.swift:187–199](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L187-L199)
**触发：** DeviceSession 发现或确认 peripheral UUID 时。<br>
**行为：** 接收 BLE 层报告的外设 UUID 并排入主队列持久化。
**捕获：** 弱捕获 self、device、session；捕获 log；参数 uuid。
**子闭包：** [dispatchqueue-main-async](ion-setperipheralhandler-dispatchqueue-main-asyn.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setperipheralhandler-closure-dispatchqueue-main-async-closure-sig1)
