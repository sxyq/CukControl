<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-let-started-await-session-startcapture-port-port-onupdate-closure-sig1"></a>
# `let started await session startcapture port port onupdate`

**源码：** [TrayDevices.swift:334–340](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L334-L340)
**触发：** 采集过程中统计变化时。<br>
**行为：** 接收 CaptureAccumulator 更新并排入 MainActor 更新对应设备及当前面板。
**捕获：** 弱捕获 self、device；捕获采集 id；参数 stats。
**子闭包：** [task](pture-port-port-onupdate-task.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-let-started-await-session-startcapture-port-port-onupdate-closure-task-closure-sig1)
