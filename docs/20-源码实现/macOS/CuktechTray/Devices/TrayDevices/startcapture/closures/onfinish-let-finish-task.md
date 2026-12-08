<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-sig1"></a>
# `let finish task`

**源码：** [TrayDevices.swift:341–356](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L341-L356)
**触发：** onFinish 收到结果后创建 finish Task。<br>
**行为：** 在主 actor 补齐采集记录的设备名称/MAC、保存归档并结束当前采集；若当前设备有目标端口记录则打开报告。
**捕获：** 弱捕获 self、device；捕获 results、profile、id、port。
**子闭包：** [let-records-results-map](let-finish-task-let-records-results-map.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-let-records-results-map-closure-sig1)
**子闭包：** [if-device-self-activedevice-let-focused-records-first-where](let-finish-task-if-device-self-activedev.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-if-device-self-activedevice-let-focused-records-first-where-closure-sig1)
