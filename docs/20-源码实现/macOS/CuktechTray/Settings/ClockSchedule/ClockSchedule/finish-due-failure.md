<a id="sym-clockschedule-clockschedule-finish-due-failure-method-sig1"></a>
# `ClockSchedule.finish(_:due:failure:)`

**签名：** `private func finish(_ id: UUID, due: Date, failure: String?)`<br>
**源码：** [ClockSchedule.swift:178–192](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L178-L192)

**职责：** 按设备命令结果完成规则状态并发布反馈。
**状态 / 副作用：** 更新规则、lastDue/next/outcome，发布 feedback，保存并重排 Timer。
**边界：** 规则已删除或 next 已改变时 return，避免旧完成结果覆盖新规则。
**并发：** 由 fire 的 MainActor Task 调用。

```mermaid
flowchart TD
    N0["清 attempts/running"]
    N1["查找 ID 与 next 同时匹配 due 的规则"]
    N2["复制 rules"]
    N3["failure 存在时消费为失败并反馈，否则记设备已确认关闭"]
    N4["持久化并 arm"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [guard-let-i-rules-firstindex-where](finish-due-failure/closures/guard-let-i-rules-firstindex-where.md#sym-clockschedule-clockschedule-finish-due-failure-closure-guard-let-i-rules-firstindex-where-closure-sig1)

## 相关实现
- 调用者：[ClockSchedule.fire(_:due:deadline:session:)](fire-due-deadline-session.md#sym-clockschedule-clockschedule-fire-due-deadline-session-method-sig1)
- 被调者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 被调者：[ClockSchedule.consume(_:due:result:)](consume-due-result.md#sym-clockschedule-clockschedule-consume-due-result-method-sig1)
- 被调者：[ClockSchedule.finish(_:due:failure:).closure@guard-let-i-rules-firstindex-where](finish-due-failure/closures/guard-let-i-rules-firstindex-where.md#sym-clockschedule-clockschedule-finish-due-failure-closure-guard-let-i-rules-firstindex-where-closure-sig1)
- 被调者：[ClockSchedule.persist(_:keepInMemoryOnFailure:)](persist-keepinmemoryonfailure.md#sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1)
- 被调者：[ClockSchedule.remove(_:)](remove.md#sym-clockschedule-clockschedule-remove-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.fire(_:due:deadline:session:)"]
    N0 --> THIS
    N1["ClockSchedule.arm()"]
    THIS --> N1
    N2["ClockSchedule.consume(_:due:result:)"]
    THIS --> N2
    N3["ClockSchedule.persist(_:keepInMemoryOnFailure:)"]
    THIS --> N3
    N4["ClockSchedule.remove(_:)"]
    THIS --> N4
    THIS["ClockSchedule.finish(_:due:failure:)"]
```
