# `PowerHistory.swift`

源码：`src/macos/Sources/CuktechCore/History/PowerHistory.swift`

历史按 C1、C2、C3、A 分开保存实测事件和断点。未更新端口不会新增事件，真实零值保留为测量值；缺测、断连及共用计量会切开相应曲线。每端口最多保留 1,800 秒或 7,200 个事件，先到上限时淘汰较早数据。采样时间使用 systemUptime，绝对时间另存用于显示和归档。

## 类型
- [PowerChartProjectionCache](PowerChartProjectionCache/README.md)
- [PowerChartReading](PowerChartReading/README.md)
- [PowerChartProjection](PowerChartProjection/README.md)
- [PowerHistory](PowerHistory/README.md)
- [PowerPoint](PowerPoint/README.md)

## 相关测试
- [PowerHistoryTests.swift](../../../../../../src/macos/Tests/CuktechCoreTests/PowerHistoryTests.swift)
