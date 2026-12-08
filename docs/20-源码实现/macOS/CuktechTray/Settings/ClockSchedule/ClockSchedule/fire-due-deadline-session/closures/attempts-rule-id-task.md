<a id="sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-sig1"></a>
# `attempts rule id task`

**源码：** [ClockSchedule.swift:167–175](../../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L167-L175)
**触发：** step 将连通且到期的规则加入 ready 后调用 fire。<br>
**行为：** 异步执行设备关闭命令并汇报成功/失败。
**捕获：** rule、due、deadline、session；弱捕获 self。
**子闭包：** [try-await-session-closescheduledports-rule-port-map](attempts-rule-id-task-try-await-session-closes.md#sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-try-await-session-closescheduledports-rule-port-map-closure-sig1)
