<a id="sym-traydevices-traycontroller-startcapture-closure-task-closure-let-started-await-session-startcapture-port-port-onupdate-closure-task-closure-sig1"></a>
# `task`

**源码：** [TrayDevices.swift:335–339](../../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L335-L339)
**触发：** onUpdate 回调将更新排入主 actor 后。<br>
**行为：** 在主 actor 确认采集 ID 仍有效后更新设备及面板统计。
**捕获：** 弱捕获 self、device；捕获 id、stats。
