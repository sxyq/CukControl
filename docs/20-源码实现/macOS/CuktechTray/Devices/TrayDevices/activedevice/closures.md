# `TrayController.activeDevice` 的简单闭包

<a id="sym-traydevices-traycontroller-activedevice-closure-var-activedevice-traydevice-settings-selecteddevice-flatmap-closure-sig1"></a>
### `var activedevice traydevice settings selecteddevice flatmap`

**源码：** [TrayDevices.swift:31–31](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L31-L31)
**触发：** 求值 activeDevice 计算属性时同步执行。<br>
**行为：** 将 selectedDevice 映射为 devices 中的运行时设备；ID 不存在时返回 nil。
**捕获：** 隐式读取 self.settings.selectedDevice 与 self.devices；闭包参数为所选 ID。
