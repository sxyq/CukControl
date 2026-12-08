<a id="sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-sig1"></a>
# `try savesettings`

**源码：** [TrayDevices.swift:110–119](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L110-L119)
**触发：** 用户确认“忘记”后，forgetActiveDevice 调用 saveSettings 时执行。<br>
**行为：** 从本机设置中移除目标设备及其定时规则，并选择剩余设备；设备列表为空时清空本机配对字段。
**捕获：** 捕获目标 id；inout 参数为 updated AppSettings。
**子闭包：** [0-devices-removeall](../closures.md#sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-0-devices-removeall-closure-sig1)
**子闭包：** [0-clockrules-removeall](../closures.md#sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-0-clockrules-removeall-closure-sig1)
