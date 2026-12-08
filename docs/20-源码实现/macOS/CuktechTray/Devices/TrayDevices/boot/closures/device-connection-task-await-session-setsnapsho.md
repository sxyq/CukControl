<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setsnapshothandler-closure-sig1"></a>
# `await session setsnapshothandler`

**源码：** [TrayDevices.swift:181–186](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L181-L186)
**触发：** session 调用 snapshot handler 产生新 DeviceSnapshot 时。<br>
**行为：** 接收 DeviceSession 发布的新快照，并交给主队列回调处理。
**捕获：** 弱捕获 self、device、session；参数 snap。
**子闭包：** [dispatchqueue-main-async](ssion-setsnapshothandler-dispatchqueue-main-asyn.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setsnapshothandler-closure-dispatchqueue-main-async-closure-sig1)
