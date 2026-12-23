# `PowerChartView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift`

图表读取 PanelModel.chartProjection(metrics:ports:at:) 的窗口数据，按端口绘制独立时间序列。支持最近 1、5、15、30 分钟以及 W、V、A、Wh、mAh。综合模式纵向排列功率、电压、电流，分别使用独立纵轴并共享选中时间，底部显示时间刻度。悬停保留实际采样时间与缺测断点，视图消失时清除界面缓存。

`shownPorts` 读取独立的 `PanelModel.chartVisiblePorts`，默认四口，可多选；实体端口选择仅影响详情。显示抽稀仅遍历可见端口，完整采样数据继续保留。连续段中单独的真实采样点使用 `PointMark`，不同连续段保持断开。

## 类型
- [PowerAxis](PowerAxis/README.md)
- [FreshSampleDot](FreshSampleDot/README.md)
- [PowerChartView](PowerChartView/README.md)
- [LiveMetric](LiveMetric/README.md)

## 普通函数
- [nearestSampleIndex](nearestsampleindex.md#sym-powerchartview-nearestsampleindex-function-sig1)
