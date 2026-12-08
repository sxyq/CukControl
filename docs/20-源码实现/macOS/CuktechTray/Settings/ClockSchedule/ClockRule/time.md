<a id="sym-clockschedule-clockrule-time-getter-sig1"></a>
# `ClockRule.time`

**签名：** `var time: String { get }`<br>
**源码：** [ClockSchedule.swift:19–19](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L19-L19)

**职责：** 将小时与分钟格式化为规则显示时刻。
**结果：** String，格式 `%02d:%02d`；不抛错。

**流程：** 使用 String(format:) 插入小时和分钟。
**边界：** 字段越界时仍按格式化 API 输出，不做范围校验。
