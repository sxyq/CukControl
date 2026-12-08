<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setsnapshothandler-closure-dispatchqueue-main-async-closure-sig1"></a>
# `dispatchqueue main async`

**源码：** [TrayDevices.swift:182–185](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L182-L185)
**触发：** 上游快照 handler 将工作排入主队列后。<br>
**行为：** 在主队列确认回调仍属于当前设备会话后应用快照。
**捕获：** 弱捕获 self、device、session；捕获 snap。
