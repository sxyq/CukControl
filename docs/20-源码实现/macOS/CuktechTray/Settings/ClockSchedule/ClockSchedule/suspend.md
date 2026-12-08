<a id="sym-clockschedule-clockschedule-suspend-method-sig1"></a>
# `ClockSchedule.suspend()`

**签名：** `func suspend()`<br>
**源码：** [ClockSchedule.swift:50–54](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L50-L54)

**职责：** 暂停时钟检查并移除待触发 Timer。
**状态 / 副作用：** 改变 awake 与 timer；不取消已进入 attempts 的设备任务。
**边界：** timer 为 nil 时 invalidate 不执行。

```mermaid
flowchart TD
    N0["设 awake=false"]
    N1["invalidate 当前 Timer"]
    N2["将 timer 置 nil"]
    N0 --> N1
    N1 --> N2
```
