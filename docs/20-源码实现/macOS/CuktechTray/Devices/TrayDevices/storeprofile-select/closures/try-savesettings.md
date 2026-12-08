<a id="sym-traydevices-traycontroller-storeprofile-select-closure-try-savesettings-closure-sig1"></a>
# `try savesettings`

**源码：** [TrayDevices.swift:156–163](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L156-L163)
**触发：** storeProfile 调用 saveSettings 时执行。<br>
**行为：** 用 profile.id 替换既有资料或追加新资料；select 为 true 时同时选择该设备。
**捕获：** 捕获 profile 与 select；inout 参数为 updated AppSettings。
**子闭包：** [if-let-index-0-devices-firstindex-where](try-savesettings-if-let-index-0-devices-f.md#sym-traydevices-traycontroller-storeprofile-select-closure-try-savesettings-closure-if-let-index-0-devices-firstindex-where-closure-sig1)
