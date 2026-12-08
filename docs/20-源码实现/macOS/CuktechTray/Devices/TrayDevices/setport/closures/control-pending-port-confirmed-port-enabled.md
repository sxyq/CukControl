<a id="sym-traydevices-traycontroller-setport-closure-control-pending-port-confirmed-port-enabled-closure-sig1"></a>
# `control pending port confirmed port enabled`

**源码：** [TrayDevices.swift:279–281](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L279-L281)
**触发：** setPort 调用 control 后，由 control Task 执行命令。<br>
**行为：** 向当前 DeviceSession 发送指定端口的开关命令。
**捕获：** 捕获 index、enabled；参数 $0 为当前 DeviceSession；外层 port 文本用于状态提示。
