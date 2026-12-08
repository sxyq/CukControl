<a id="sym-clockschedule-clockschedule-arm-method-sig1"></a>
# `ClockSchedule.arm()`

**签名：** `private func arm()`<br>
**源码：** [ClockSchedule.swift:102–116](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L102-L116)

**职责：** 将下一次规则时间或 pending 截止时间装入单次 Timer。
**状态 / 副作用：** 失效旧 Timer、可能创建并注册新 Timer。
**边界：** 休眠或无未来日期时不保留 Timer；最小 delay 为 0.5 秒。

```mermaid
flowchart TD
    N0["invalidate 并清旧 Timer"]
    N1["awake=false 返回"]
    N2["为每条规则选 pendingSince+pendingLimit 或 next，过滤未来时间取最早"]
    N3["无候选返回"]
    N4["创建 repeats=false Timer，加入主 RunLoop common mode 并保存引用"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](arm/closures.md)

## 相关实现
- 调用者：[ClockSchedule.add(device:port:daily:time:)](add-device-port-daily-time.md#sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1)
- 调用者：[ClockSchedule.finish(_:due:failure:)](finish-due-failure.md#sym-clockschedule-clockschedule-finish-due-failure-method-sig1)
- 调用者：[ClockSchedule.remove(_:)](remove.md#sym-clockschedule-clockschedule-remove-method-sig1)
- 调用者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)
- 调用者：[ClockSchedule.timeZoneChanged()](timezonechanged.md#sym-clockschedule-clockschedule-timezonechanged-method-sig1)
- 被调者：[ClockSchedule.add(device:port:daily:time:)](add-device-port-daily-time.md#sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1)
- 被调者：[ClockSchedule.arm().closure@filter](arm/closures.md#sym-clockschedule-clockschedule-arm-closure-filter-closure-sig1)
- 被调者：[ClockSchedule.arm().closure@let-next-rules-compactmap](arm/closures.md#sym-clockschedule-clockschedule-arm-closure-let-next-rules-compactmap-closure-sig1)
- 被调者：[ClockSchedule.arm().closure@let-timer-timer-timeinterval-max-0-5-next-timeintervalsince-now-repeats-false](arm/closures.md#sym-clockschedule-clockschedule-arm-closure-let-timer-timer-timeinterval-max-0-5-next-timeintervalsince-now-repeats-false-closure-sig1)
- 被调者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.add(device:port:daily:time:)"]
    N0 --> THIS
    N1["ClockSchedule.finish(_:due:failure:)"]
    N1 --> THIS
    N2["ClockSchedule.remove(_:)"]
    N2 --> THIS
    N3["ClockSchedule.step()"]
    N3 --> THIS
    N4["ClockSchedule.timeZoneChanged()"]
    N4 --> THIS
    N5["ClockSchedule.add(device:port:daily:time:)"]
    THIS --> N5
    N6["ClockSchedule.step()"]
    THIS --> N6
    THIS["ClockSchedule.arm()"]
```
