<a id="sym-clockschedule-clockschedule-finish-due-failure-closure-guard-let-i-rules-firstindex-where-closure-sig1"></a>
# `guard let i rules firstindex where`

**源码：** [ClockSchedule.swift:181–181](../../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L181-L181)
**触发：** finish 开始校验规则时同步逐项调用。<br>
**行为：** 只接受仍处于本次 due 的规则完成回调。
**捕获：** id、due。
