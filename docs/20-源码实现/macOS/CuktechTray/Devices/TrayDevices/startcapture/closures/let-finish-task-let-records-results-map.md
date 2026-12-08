<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-onfinish-closure-let-finish-task-closure-let-records-results-map-closure-sig1"></a>
# `let records results map`

**源码：** [TrayDevices.swift:343–348](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L343-L348)
**触发：** 完成任务执行 results.map 时对每条记录调用。<br>
**行为：** 复制每条 CaptureResult，并填入本次采集设备的 MAC 与名称。
**捕获：** 参数 record；捕获 profile.mac 与 profile.name。
