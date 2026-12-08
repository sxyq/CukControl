# `ClockSchedule.timeZoneChanged()` 的简单闭包

<a id="sym-clockschedule-clockschedule-timezonechanged-closure-let-usedtoday-rule-lastdue-map-closure-sig1"></a>
### `let usedtoday rule lastdue map`

**源码：** [ClockSchedule.swift:90–90](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L90-L90)
**触发：** rule.lastDue 非 nil 时同步执行。<br>
**行为：** 判断规则是否已在当前日历日执行。
**捕获：** calendar、now。
