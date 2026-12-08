<a id="sym-clockschedule-clockschedule-didforgetdevice-method-sig1"></a>
# `ClockSchedule.didForgetDevice(_:)`

**签名：** `func didForgetDevice(_ device: String)`<br>
**源码：** [ClockSchedule.swift:74–81](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L74-L81)

**职责：** 设备被遗忘时取消其任务并从内存规则集中移除。
**状态 / 副作用：** 取消匹配任务、改变 running/rules；重新扫描并重设调度 Timer；本方法不直接调用 save。
**边界：** 没有匹配规则时仍执行 removeAll 和 step。
**并发：** 同步状态操作；取消的异步设备任务依 API 取消行为结束。

```mermaid
flowchart TD
    N0["遍历该设备规则并取消对应 attempt、移除 running"]
    N1["removeAll 删除规则"]
    N2["调用 step"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](didforgetdevice/closures.md)

## 相关实现
- 被调者：[ClockSchedule.didForgetDevice(_:).closure@rules-removeall](didforgetdevice/closures.md#sym-clockschedule-clockschedule-didforgetdevice-closure-rules-removeall-closure-sig1)
- 被调者：[ClockSchedule.remove(_:)](remove.md#sym-clockschedule-clockschedule-remove-method-sig1)
- 被调者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.remove(_:)"]
    THIS --> N0
    N1["ClockSchedule.step()"]
    THIS --> N1
    THIS["ClockSchedule.didForgetDevice(_:)"]
```
