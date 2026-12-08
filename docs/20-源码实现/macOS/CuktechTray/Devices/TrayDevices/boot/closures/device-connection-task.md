<a id="sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-sig1"></a>
# `device connection task`

**源码：** [TrayDevices.swift:178–203](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L178-L203)
**触发：** boot 创建并保存 device.connection 时开始。<br>
**行为：** 等待前一会话退役完成，确认 Task 未取消且 session 仍是设备当前会话，再注册快照、外设和日志回调并启动会话。
**捕获：** [weak self, weak device, session]；使用 poll、log、retiring 与 session；弱引用避免控制器和设备被任务长期持有。
**子闭包：** [await-session-setsnapshothandler](device-connection-task-await-session-setsnapsho.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setsnapshothandler-closure-sig1)
**子闭包：** [await-session-setperipheralhandler](device-connection-task-await-session-setperiphe.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setperipheralhandler-closure-sig1)
**子闭包：** [await-session-setloghandler](device-connection-task-await-session-setloghand.md#sym-traydevices-traycontroller-boot-closure-device-connection-task-closure-await-session-setloghandler-closure-sig1)
