<a id="sym-traydevices-traycontroller-control-pending-confirmed-closure-task-closure-sig1"></a>
# `task`

**源码：** [TrayDevices.swift:298–318](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L298-L318)
**触发：** control 通过 guard 后创建 Task 时开始。<br>
**行为：** 运行设备控制命令，读取新快照并更新设备/面板；失败时显示错误并记录日志，最后清除 busy。
**捕获：** 捕获 self、device、session、command、confirmed；使用 pending 设置初始反馈。
