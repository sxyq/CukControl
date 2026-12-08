# `ClockSchedule`

源码：[ClockSchedule.swift:28–207](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L28-L207)

按墙钟执行；错过两小时内补发，连接后最多等待五分钟。

## 属性
- `lateLimit`
- `pendingLimit`
- `rules`
- `error`
- `running`
- `save`
- `connectedSession`
- `onFeedback`
- `timer`
- `attempts`
- `awake`

## 实现入口
- [init(rules:)](init-rules.md#sym-clockschedule-clockschedule-init-rules-initializer-sig1)
- [resume()](resume.md#sym-clockschedule-clockschedule-resume-method-sig1)
- [suspend()](suspend.md#sym-clockschedule-clockschedule-suspend-method-sig1)
- [add(device:port:daily:time:)](add-device-port-daily-time.md#sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1)
- [remove(_:)](remove.md#sym-clockschedule-clockschedule-remove-method-sig1)
- [didForgetDevice(_:)](didforgetdevice.md#sym-clockschedule-clockschedule-didforgetdevice-method-sig1)
- [timeZoneChanged()](timezonechanged.md#sym-clockschedule-clockschedule-timezonechanged-method-sig1)
- [arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- [step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)
- [consume(_:due:result:)](consume-due-result.md#sym-clockschedule-clockschedule-consume-due-result-method-sig1)
- [fire(_:due:deadline:session:)](fire-due-deadline-session.md#sym-clockschedule-clockschedule-fire-due-deadline-session-method-sig1)
- [finish(_:due:failure:)](finish-due-failure.md#sym-clockschedule-clockschedule-finish-due-failure-method-sig1)
- [persist(_:keepInMemoryOnFailure:)](persist-keepinmemoryonfailure.md#sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1)
