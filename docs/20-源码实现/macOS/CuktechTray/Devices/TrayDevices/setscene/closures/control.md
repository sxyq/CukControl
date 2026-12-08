<a id="sym-traydevices-traycontroller-setscene-closure-control-closure-sig1"></a>
# `control`

**源码：** [TrayDevices.swift:285–285](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L285-L285)
**触发：** setScene 调用 control 后，由 control Task 执行命令。<br>
**行为：** 向当前 DeviceSession 发送充电模式命令。
**捕获：** 捕获 mode；参数 $0 为当前 DeviceSession。
