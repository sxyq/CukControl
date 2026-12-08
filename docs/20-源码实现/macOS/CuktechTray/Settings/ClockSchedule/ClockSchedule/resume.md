<a id="sym-clockschedule-clockschedule-resume-method-sig1"></a>
# `ClockSchedule.resume()`

**签名：** `func resume()`<br>
**源码：** [ClockSchedule.swift:45–48](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L45-L48)

**职责：** 启用调度并立即扫描已到期规则。

**流程：** 设 awake=true；调用 step()。
**状态 / 副作用：** 改变 awake；step 可能保存规则、发布反馈、启动设备命令并重设 Timer。
**边界：** 重复 resume 仍会再次 step，不另作去重。

## 相关实现
- 被调者：[ClockSchedule.step()](step.md#sym-clockschedule-clockschedule-step-method-sig1)

**需求：** [R-09](../../../../../../10-需求/产品需求索引.md)
