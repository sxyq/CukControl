<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-sig1"></a>
# `task`

**源码：** [TrayDevices.swift:332–377](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L332-L377)
**触发：** startCapture 在设置 captureID 后创建 Task。<br>
**行为：** 启动指定端口采集、接收增量统计和结束记录；校验采集 ID 与会话身份后发布或清理状态。
**捕获：** [weak self, weak device, session]；捕获 id、profile、port；创建的回调再捕获必要标识。
**子闭包：** [let-started-await-session-startcapture-port-port-onupdate](task-let-started-await-sessio.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-let-started-await-session-startcapture-port-port-onupdate-closure-sig1)
**子闭包：** [onfinish](task-onfinish.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-sig1)
