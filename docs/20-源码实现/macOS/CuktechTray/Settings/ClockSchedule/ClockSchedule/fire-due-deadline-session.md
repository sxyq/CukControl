<a id="sym-clockschedule-clockschedule-fire-due-deadline-session-method-sig1"></a>
# `ClockSchedule.fire(_:due:deadline:session:)`

**签名：** `private func fire(_ rule: ClockRule, due: Date, deadline: Date, session: DeviceSession)`<br>
**源码：** [ClockSchedule.swift:165–176](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L165-L176)

**职责：** 执行已准备好的定时关端口命令。
**状态 / 副作用：** 创建并保存 Task，发出蓝牙设备命令；更新 running/attempts。
**边界：** rule.port=nil 传 nil 表示全部口；deadline 传给 DeviceSession。

```mermaid
flowchart TD
    N0["插入 running"]
    N1["为 rule.id 创建 MainActor Task"]
    N2["调用 closeScheduledPorts，port 从 1 基转为 0 基"]
    N3["catch 错误"]
    N4["调用 finish"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [attempts-rule-id-task](fire-due-deadline-session/closures/attempts-rule-id-task.md#sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-sig1)

## 相关实现
- 调用者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)
- 被调者：[ClockSchedule.finish(_:due:failure:)](finish-due-failure.md#sym-clockschedule-clockschedule-finish-due-failure-method-sig1)
- 被调者：[ClockSchedule.fire(_:due:deadline:session:).closure@attempts-rule-id-task](fire-due-deadline-session/closures/attempts-rule-id-task.md#sym-clockschedule-clockschedule-fire-due-deadline-session-closure-attempts-rule-id-task-closure-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.step()"]
    N0 --> THIS
    N1["ClockSchedule.finish(_:due:failure:)"]
    THIS --> N1
    THIS["ClockSchedule.fire(_:due:deadline:session:)"]
```
