<a id="sym-clockschedule-clockschedule-consume-due-result-method-sig1"></a>
# `ClockSchedule.consume(_:due:result:)`

**签名：** `private static func consume(_ rule: inout ClockRule, due: Date, result: String)`<br>
**源码：** [ClockSchedule.swift:158–163](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L158-L163)

**职责：** 记录某次 due 已消费并推进每日规则。
**状态 / 副作用：** 修改传入 ClockRule 的四个状态字段。
**边界：** 每日 occurrence 可为 nil；一次性规则 next 必为 nil。

```mermaid
flowchart TD
    N0["写 lastDue"]
    N1["清 pendingSince"]
    N2["daily 时从 due+1 秒计算下一次 occurrence，否则 next=nil"]
    N3["写 outcome"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ClockSchedule.finish(_:due:failure:)](finish-due-failure.md#sym-clockschedule-clockschedule-finish-due-failure-method-sig1)
- 调用者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.finish(_:due:failure:)"]
    N0 --> THIS
    N1["ClockSchedule.step()"]
    N1 --> THIS
    THIS["ClockSchedule.consume(_:due:result:)"]
```
