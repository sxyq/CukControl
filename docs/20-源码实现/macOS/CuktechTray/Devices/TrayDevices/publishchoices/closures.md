# `TrayController.publishChoices().closure@panel-model-devices-settings-devices-compactmap` 的简单闭包

<a id="sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-devices-profile-id-map-closure-sig1"></a>
### `devices profile id map`

**源码：** [TrayDevices.swift:253–253](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L253-L253)
**触发：** compactMap 闭包查到 devices[profile.id] 后调用 map。<br>
**行为：** 为已存在的 TrayDevice 创建 DeviceChoice，显示其 profile 与连接状态。
**捕获：** 参数 $0 为 TrayDevice；捕获 profile。
