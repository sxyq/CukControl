<a id="sym-traydevices-traycontroller-showwizard-for-closure-wizardcontroller-show-target-profile-closure-sig1"></a>
# `wizardcontroller show target profile`

**源码：** [TrayDevices.swift:136–152](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L136-L152)
**触发：** 配对或重新配对流程调用 onDone 时执行。<br>
**行为：** 接收配对完成的 DeviceProfile；已有设备保留本机名称、启用状态和已绑定外设，再持久化并重启对应运行设备。
**捕获：** 弱捕获 self；捕获 profile；参数 incoming；在回调内读取已有设备。
