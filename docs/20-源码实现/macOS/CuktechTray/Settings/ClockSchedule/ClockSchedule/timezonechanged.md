<a id="sym-clockschedule-clockschedule-timezonechanged-method-sig1"></a>
# `ClockSchedule.timeZoneChanged()`

**签名：** `func timeZoneChanged()`<br>
**源码：** [ClockSchedule.swift:83–100](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L83-L100)

**职责：** 时区变化后重算每日规则的墙钟 occurrence。
**状态 / 副作用：** 更新 next、可能保存规则、扫描到期项并安排 Timer。
**边界：** awake=false 无操作；pending 规则不改 next；同日已执行的每日规则跳过当日剩余 occurrence。

```mermaid
flowchart TD
    N0["非 awake 返回"]
    N1["复制 rules"]
    N2["只重算 daily 且无 pendingSince 的项"]
    N3["若今天已 due 则从当天 23:59:59 后搜索"]
    N4["更改后持久化，失败 arm 后返回"]
    N5["成功后 step 并 arm"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](timezonechanged/closures.md)

## 相关实现
- 被调者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 被调者：[ClockSchedule.persist(_:keepInMemoryOnFailure:)](persist-keepinmemoryonfailure.md#sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1)
- 被调者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)
- 被调者：[ClockSchedule.timeZoneChanged().closure@let-usedtoday-rule-lastdue-map](timezonechanged/closures.md#sym-clockschedule-clockschedule-timezonechanged-closure-let-usedtoday-rule-lastdue-map-closure-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.arm()"]
    THIS --> N0
    N1["ClockSchedule.persist(_:keepInMemoryOnFailure:)"]
    THIS --> N1
    N2["ClockSchedule.step()"]
    THIS --> N2
    THIS["ClockSchedule.timeZoneChanged()"]
```
