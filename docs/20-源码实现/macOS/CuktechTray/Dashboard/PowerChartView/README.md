# `PowerChartView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift`

图表读取 PanelModel.chartProjection() 的窗口投影，按端口绘制独立时间序列。支持最近 1、5、15、30 分钟以及 W、V、A、Wh、mAh；悬停显示端口实际采样时间，断点后不延伸读数，单个真实点和零值仍可见。视图消失时清除投影缓存。

`shownPorts` 只读取 `focusedPort`：`nil` 显示四口，端口编号只显示对应一路。图例调用上层选择回调，同步端口详情；重复点击同一端口不会清空曲线。每个连续分段中独立的采样点使用 `PointMark` 显示，真实缺测仍分段。

## 类型
- [PowerAxis](PowerAxis/README.md)
- [FreshSampleDot](FreshSampleDot/README.md)
- [PowerChartView](PowerChartView/README.md)
- [LiveMetric](LiveMetric/README.md)

## 普通函数
- [nearestSampleIndex](nearestsampleindex.md#sym-powerchartview-nearestsampleindex-function-sig1)
