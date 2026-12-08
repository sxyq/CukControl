<a id="sym-clockschedule-clockrule-occurrence-from-direction-method-sig1"></a>
# `ClockRule.occurrence(from:direction:)`

**签名：** `func occurrence(from date: Date, direction: Calendar.SearchDirection = .forward) -> Date?`<br>
**源码：** [ClockSchedule.swift:21–24](../../../../../../../src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift#L21-L24)

**职责：** 寻找从给定日期开始、匹配规则小时和分钟的日历 occurrence。
**结果：** Date?；日历找不到严格匹配时 nil；不抛错。
**边界：** 夏令时不存在的墙钟时刻可返回 nil；重复时刻选择第一次。

```mermaid
flowchart TD
    N0["取自动更新时区 Calendar"]
    N1["匹配 hour/minute/second=0"]
    N2["采用 strict 匹配和 repeatedTimePolicy.first"]
    N3["按 direction 搜索"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```
