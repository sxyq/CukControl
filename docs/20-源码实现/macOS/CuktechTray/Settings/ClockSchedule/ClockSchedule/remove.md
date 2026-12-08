<a id="sym-clockschedule-clockschedule-remove-method-sig1"></a>
# `ClockSchedule.remove(_:)`

**签名：** `func remove(_ id: UUID)`<br>
**源码：** [ClockSchedule.swift:64–72](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L64-L72)

**职责：** 持久化移除指定规则；保存成功后取消对应执行任务。
**状态 / 副作用：** 保存规则数组；可能取消任务、变更 running、重排 Timer。
**边界：** 目标 ID 不存在时仍尝试保存过滤后的等价数组。

```mermaid
flowchart TD
    N0["以 filter 生成不含 id 的规则数组并 persist"]
    N1["成功则取消 attempts[id]、移除 running 并 step"]
    N2["失败则 arm"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [if-persist-rules-filter](remove/closures/if-persist-rules-filter.md#sym-clockschedule-clockschedule-remove-closure-if-persist-rules-filter-closure-sig1)

## 相关实现
- 调用者：[ClockSchedule.didForgetDevice(_:)](didforgetdevice.md#sym-clockschedule-clockschedule-didforgetdevice-method-sig1)
- 调用者：[ClockSchedule.finish(_:due:failure:)](finish-due-failure.md#sym-clockschedule-clockschedule-finish-due-failure-method-sig1)
- 被调者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 被调者：[ClockSchedule.persist(_:keepInMemoryOnFailure:)](persist-keepinmemoryonfailure.md#sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1)
- 被调者：[ClockSchedule.remove(_:).closure@if-persist-rules-filter](remove/closures/if-persist-rules-filter.md#sym-clockschedule-clockschedule-remove-closure-if-persist-rules-filter-closure-sig1)
- 被调者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.didForgetDevice(_:)"]
    N0 --> THIS
    N1["ClockSchedule.finish(_:due:failure:)"]
    N1 --> THIS
    N2["ClockSchedule.arm()"]
    THIS --> N2
    N3["ClockSchedule.persist(_:keepInMemoryOnFailure:)"]
    THIS --> N3
    N4["ClockSchedule.step()"]
    THIS --> N4
    THIS["ClockSchedule.remove(_:)"]
```

**需求：** [R-09](../../../../../../10-需求/产品需求索引.md)
