# `ClockSchedule.swift`

源码：`src/macos/Sources/CuktechTray/Settings/ClockSchedule.swift`

## 文件职责与时钟行为
ClockRule 以设备、端口、每日/单次和墙钟时刻描述关闭规则。ClockSchedule 使用 `Calendar.autoupdatingCurrent` 和主 RunLoop 一次性 Timer；到点时最多补执行两小时，离线最多等五分钟。正在执行的规则若应用中断，不会自动重发。写入和执行失败会更新 outcome/feedback。ClockScheduleView 只读 schedule 状态并提交 add/remove。
当前源码索引没有 ClockSchedule 的直接测试。CSV 在 `ClockSchedule.add` 行关联的 CaptureTests/PowerHistoryTests 验证采集统计和历史，不覆盖定时规则；这些测试未在本轮执行。

## 类型
- [ClockScheduleView](ClockScheduleView/README.md)
- [ClockSchedule](ClockSchedule/README.md)
- [ClockRule](ClockRule/README.md)
