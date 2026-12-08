<a id="sym-traycontroller-traycontroller-timezonechanged-method-sig1"></a>
# `TrayController.timeZoneChanged()`

**签名：** `@objc private func timeZoneChanged()`<br>
**源码：** [TrayController.swift:432–432](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L432-L432)

**职责：** 时区变化时重算本机定时规则。

**流程：** schedule.timeZoneChanged。
**状态 / 副作用：** 可能重算/保存每日规则 timer。
**边界：** awake=false 时由 schedule 忽略。
