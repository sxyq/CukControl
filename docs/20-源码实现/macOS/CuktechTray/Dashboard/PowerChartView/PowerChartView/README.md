# `PowerChartView`

源码：[PowerChartView.swift:93–118](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L93-L118)

[初始化](init-model-compact-active.md) 接收模型、紧凑布局和激活状态。[body](body.md) 控制可见性和高度占位，`PowerChartContent` 负责指标、端口、纵轴和绘制。

显示缓存按历史修订、曲线时刻、时间范围、指标、端口及绘图区宽度复用。每条连续曲线按时间桶保留首尾和极值，孤立样本用圆点；[悬停读数](../PowerChartContent/selectedreading-port-metric.md) 从原始样本取值，不跨缺测断点。
