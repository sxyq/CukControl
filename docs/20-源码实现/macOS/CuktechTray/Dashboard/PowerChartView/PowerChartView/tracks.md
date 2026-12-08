<a id="sym-powerchartview-powerchartview-tracks-getter-sig1"></a>
# `PowerChartView.tracks`

**签名：** `private var tracks: [[PowerChartReading]] { get }`<br>
**源码：** [PowerChartView.swift:58–58](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L58-L58)

**职责：** 取当前指标在四端口上的投影读数轨迹。
**结果：** [[PowerChartReading]]。

**流程：** 返回 projection.readings[metric.index]。 源码定位 L58–L58：<code>private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }</code>
**边界：** index 来自 LiveMetric 固定 0...4 映射。
