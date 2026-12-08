<a id="sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-sig1"></a>
# `panel model devices settings devices compactmap`

**源码：** [TrayDevices.swift:252–254](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L252-L254)
**触发：** publishChoices 更新面板设备列表时逐项执行。<br>
**行为：** 把设置中的 DeviceProfile 转成当前可运行设备选择项；未找到运行时设备时跳过。
**捕获：** 隐式读取 self.devices；参数 profile。
**子闭包：** [devices-profile-id-map](../closures.md#sym-traydevices-traycontroller-publishchoices-closure-panel-model-devices-settings-devices-compactmap-closure-devices-profile-id-map-closure-sig1)
