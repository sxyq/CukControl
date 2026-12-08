<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-sig1"></a>
# `onfinish`

**源码：** [TrayDevices.swift:340–358](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L340-L358)
**触发：** DeviceSession 完成采集并调用 onFinish 时。<br>
**行为：** 接收采集完成记录，等待主 actor 保存与展示流程结束。
**捕获：** 弱捕获 self、device；捕获 results、profile、id、port。
**子闭包：** [let-finish-task](onfinish-let-finish-task.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-sig1)
