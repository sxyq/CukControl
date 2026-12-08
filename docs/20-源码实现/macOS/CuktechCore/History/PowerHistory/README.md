# `PowerHistory.swift`

源码：`src/macos/Sources/CuktechCore/History/PowerHistory.swift`

PowerPoint 的 `t` 使用 systemUptime 单调秒；`watts` 缺值为负数，`samples` 缺值为 nil。PowerHistory 只保留最多 1800 点，短于 0.4 秒的相邻快照节流。

## 类型
- [PowerChartProjectionCache](PowerChartProjectionCache/README.md)
- [PowerChartReading](PowerChartReading/README.md)
- [PowerChartProjection](PowerChartProjection/README.md)
- [PowerHistory](PowerHistory/README.md)
- [PowerPoint](PowerPoint/README.md)

## 相关测试
- [PowerHistoryTests.swift](../../../../../../src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift)
