<a id="sym-clockschedule-clockschedule-add-device-port-daily-time-method-sig1"></a>
# `ClockSchedule.add(device:port:daily:time:)`

**签名：** `func add(device: String, port: Int?, daily: Bool, time: Date)`<br>
**源码：** [ClockSchedule.swift:56–62](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L56-L62)

**职责：** 创建单次或每日端口关闭规则并保存。
**状态 / 副作用：** 新增规则或发布保存错误；可能启动/重排 Timer 及到期任务。
**边界：** Calendar 无法给出 hour/minute 时不新增；port 范围未在 add 中验证。

```mermaid
flowchart TD
    N0["从自动时区 Calendar 提取 hour/minute"]
    N1["字段缺失则返回"]
    N2["构造 ClockRule 并计算 next"]
    N3["保存成功后 step，失败后 arm"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 被调者：[ClockSchedule.arm()](arm.md#sym-clockschedule-clockschedule-arm-method-sig1)
- 被调者：[ClockSchedule.persist(_:keepInMemoryOnFailure:)](persist-keepinmemoryonfailure.md#sym-clockschedule-clockschedule-persist-keepinmemoryonfailure-method-sig1)
- 被调者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)

```mermaid
flowchart LR
    N0["ClockSchedule.arm()"]
    N0 --> THIS
    N1["ClockSchedule.arm()"]
    THIS --> N1
    N2["ClockSchedule.persist(_:keepInMemoryOnFailure:)"]
    THIS --> N2
    N3["ClockSchedule.step()"]
    THIS --> N3
    THIS["ClockSchedule.add(device:port:daily:time:)"]
```

**需求：** [R-09](../../../../../../10-需求/产品需求索引.md)
