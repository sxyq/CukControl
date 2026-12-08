# `TrayController.forgetActiveDevice().closure@try-savesettings` 的简单闭包

<a id="sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-0-devices-removeall-closure-sig1"></a>
### `0 devices removeall`

**源码：** [TrayDevices.swift:111–111](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L111-L111)
**触发：** forgetActiveDevice 的 saveSettings 闭包调用 devices.removeAll 时逐项执行。<br>
**行为：** 筛除 profile.id 等于待忘记设备 ID 的设备记录。
**捕获：** 捕获 id；$0 为当前 DeviceProfile。

<a id="sym-traydevices-traycontroller-forgetactivedevice-closure-try-savesettings-closure-0-clockrules-removeall-closure-sig1"></a>
### `0 clockrules removeall`

**源码：** [TrayDevices.swift:112–112](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L112-L112)
**触发：** forgetActiveDevice 的 saveSettings 闭包调用 clockRules.removeAll 时逐项执行。<br>
**行为：** 筛除归属待忘记设备的 Mac 定时规则。
**捕获：** 捕获 id；$0 为当前时钟规则。
