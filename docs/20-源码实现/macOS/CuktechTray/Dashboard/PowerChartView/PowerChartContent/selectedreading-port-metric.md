<a id="sym-powerchartview-powerchartcontent-selectedreading-port-metric-method-sig1"></a>
# `PowerChartContent.selectedReading(port:metric:)`

**签名：** `private func selectedReading(port: Int, metric: LiveMetric = .power) -> PowerChartReading?`<br>
**源码：** [PowerChartView.swift:186–204](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L186-L204)

**职责：** 对选定指标与端口的原始读数二分查找游标时刻及之前的最后一个样本，再查找严格晚于样本的第一个断点。无读数、断点已到达或超过样本有效间隔时返回 nil；保留真实零值。悬停取数不使用绘图抽稀结果。

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
