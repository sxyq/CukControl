# `ClockSchedule.arm()` 的简单闭包

<a id="sym-clockschedule-clockschedule-arm-closure-let-next-rules-compactmap-closure-sig1"></a>
### `let next rules compactmap`

**源码：** [ClockSchedule.swift:107–109](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L107-L109)
**触发：** arm 扫描每条规则时同步调用。<br>
**行为：** 为每条规则生成 pending 截止时间或 next 日期候选。
**捕获：** pendingLimit。
**子闭包：** [rule-pendingsince-map](closures.md#sym-clockschedule-clockschedule-arm-closure-let-next-rules-compactmap-closure-rule-pendingsince-map-closure-sig1)

<a id="sym-clockschedule-clockschedule-arm-closure-let-next-rules-compactmap-closure-rule-pendingsince-map-closure-sig1"></a>
### `rule pendingsince map`

**源码：** [ClockSchedule.swift:108–108](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L108-L108)
**触发：** pendingSince 有值时调用。<br>
**行为：** 把 pendingSince 转成五分钟等待截止时间。
**捕获：** Self.pendingLimit。

<a id="sym-clockschedule-clockschedule-arm-closure-filter-closure-sig1"></a>
### `filter`

**源码：** [ClockSchedule.swift:109–109](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L109-L109)
**触发：** 每个非 nil 日期候选经 filter 时执行。<br>
**行为：** 排除不晚于当前时间的日期候选。
**捕获：** now。

<a id="sym-clockschedule-clockschedule-arm-closure-let-timer-timer-timeinterval-max-0-5-next-timeintervalsince-now-repeats-false-closure-sig1"></a>
### `let timer timer timeinterval max 0 5 next timeintervalsince now repeats false`

**源码：** [ClockSchedule.swift:111–113](../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L111-L113)
**触发：** Timer 到期。<br>
**行为：** Timer 到期后调用 step 重新扫描规则。
**捕获：** 弱引用 self。
