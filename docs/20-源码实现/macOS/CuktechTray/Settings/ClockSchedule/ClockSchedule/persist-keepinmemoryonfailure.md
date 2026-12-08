<a id="sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1"></a>
# `ClockSchedule.persist(_:keepInMemoryOnFailure:)`

**签名：** `private func persist(_ updated: [ClockRule], keepInMemoryOnFailure: Bool = false) -> Bool`<br>
**源码：** [ClockSchedule.swift:195–206](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L195-L206)

**职责：** 调用保存回调并统一提交或报告失败状态。
**结果：** Bool；保存成功 true，catch 后 false；错误转为 localizedDescription，不外抛。
**状态 / 副作用：** 调用外部保存逻辑；修改 rules/error。
**边界：** save 为 nil 时 optional call 不抛错，按成功路径更新内存规则。

```mermaid
flowchart TD
    N0["try save?(updated)"]
    N1["成功替换 rules、清 error 并返回 true"]
    N2["失败按开关可保留 updated，设置错误文本并返回 false"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[ClockSchedule.add(device:port:daily:time:)](add-device-port-daily-time.md#sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1)
- 调用者：[ClockSchedule.finish(_:due:failure:)](finish-due-failure.md#sym-clockschedule-clockschedule-finish-due-failure-method-sig1)
- 调用者：[ClockSchedule.remove(_:)](remove.md#sym-clockschedule-clockschedule-remove-method-sig1)
- 调用者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)
- 调用者：[ClockSchedule.timeZoneChanged()](timezonechanged.md#sym-clockschedule-clockschedule-timezonechanged-method-sig1)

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
    THIS["ClockSchedule.persist(_:keepInMemoryOnFailure:)"]
```
