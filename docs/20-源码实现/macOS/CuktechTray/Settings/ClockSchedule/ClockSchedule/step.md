<a id="sym-clockschedule-clockschedule-step-method-sig1"></a>
# `ClockSchedule.step()`

**签名：** `func step()`<br>
**源码：** [ClockSchedule.swift:118–156](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L118-L156)

**职责：** 处理到期规则、离线等待、超时放弃和设备命令排程。
**状态 / 副作用：** 变更 rules/outcome/pendingSince，触发 save、feedback、异步 session 命令及 Timer。
**边界：** awake=false 返回；过期、中断及离线超时均消费本次；保存失败时停止本轮派发并 arm。
**并发：** 自身同步运行；fire 将设备调用放入 MainActor Task；每次 Timer 触发重新扫描。

```mermaid
flowchart TD
    N0["非 awake 返回"]
    N1["复制规则并逐条检查 due"]
    N2["已中断执行、超过 lateLimit、等待超过 pendingLimit 三类分别 consume"]
    N3["已在 attempts 的规则保持执行中"]
    N4["有 session 则加入 ready，无 session 标等待"]
    N5["先持久化更新"]
    N6["再发 skipped feedback、fire ready 并 arm"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 相关实现
- 调用者：[ClockSchedule.add(device:port:daily:time:)](add-device-port-daily-time.md#sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1)
- 调用者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 调用者：[ClockSchedule.didForgetDevice(_:)](didforgetdevice.md#sym-clockschedule-clockschedule-didforgetdevice-method-sig1)
- 调用者：[ClockSchedule.remove(_:)](remove.md#sym-clockschedule-clockschedule-remove-method-sig1)
- 调用者：[ClockSchedule.resume()](resume.md#sym-clockschedule-clockschedule-resume-method-sig1)
- 调用者：[ClockSchedule.timeZoneChanged()](timezonechanged.md#sym-clockschedule-clockschedule-timezonechanged-method-sig1)
- 被调者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 被调者：[ClockSchedule.consume(_:due:result:)](consume-due-result.md#sym-clockschedule-clockschedule-consume-due-result-method-sig1)
- 被调者：[ClockSchedule.fire(_:due:deadline:session:)](fire-due-deadline-session.md#sym-clockschedule-clockschedule-fire-due-deadline-session-method-sig1)
- 被调者：[ClockSchedule.persist(_:keepInMemoryOnFailure:)](persist-keepinmemoryonfailure.md#sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.add(device:port:daily:time:)"]
    N0 --> THIS
    N1["ClockSchedule.arm()"]
    N1 --> THIS
    N2["ClockSchedule.didForgetDevice(_:)"]
    N2 --> THIS
    N3["ClockSchedule.remove(_:)"]
    N3 --> THIS
    N4["ClockSchedule.resume()"]
    N4 --> THIS
    N5["ClockSchedule.timeZoneChanged()"]
    N5 --> THIS
    N6["ClockSchedule.arm()"]
    THIS --> N6
    N7["ClockSchedule.consume(_:due:result:)"]
    THIS --> N7
    N8["ClockSchedule.fire(_:due:deadline:session:)"]
    THIS --> N8
    N9["ClockSchedule.persist(_:keepInMemoryOnFailure:)"]
    THIS --> N9
    THIS["ClockSchedule.step()"]
```

**需求：** [R-09](../../../../../../10-需求/产品需求索引.md)
