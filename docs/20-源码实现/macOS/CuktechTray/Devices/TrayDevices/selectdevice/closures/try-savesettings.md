<a id="sym-traydevices-traycontroller-selectdevice-closure-try-savesettings-closure-sig1"></a>
# `try savesettings`

**源码：** [TrayDevices.swift:53–53](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L53-L53)
**触发：** selectDevice 调用 saveSettings 时执行。<br>
**行为：** 把 selectedDevice 更新为调用者选定的设备 ID。
**捕获：** 捕获 id；inout 参数为 updated AppSettings。
