<a id="sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-try-await-session-closescheduledports-rule-port-map-closure-sig1"></a>
# `try await session closescheduledports rule port map`

**源码：** [ClockSchedule.swift:170–170](../../../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L170-L170)
**触发：** closeScheduledPorts 求值参数时；port 非 nil 执行。<br>
**行为：** 将 ClockRule 的 1 基端口号转换为设备 API 使用的 0 基索引。
**捕获：** 无外部值；读取闭包参数。
