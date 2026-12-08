<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setperipheralhandler-closure-dispatchqueue-main-async-closure-sig1"></a>
# `dispatchqueue main async`

**源码：** [TrayDevices.swift:188–198](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L188-L198)
**触发：** 外设 UUID handler 将工作排入主队列后。<br>
**行为：** 核对会话身份后保存 peripheralId 并更新设备资料；保存失败时写日志。
**捕获：** 弱捕获 self、device、session；捕获 uuid、log。
