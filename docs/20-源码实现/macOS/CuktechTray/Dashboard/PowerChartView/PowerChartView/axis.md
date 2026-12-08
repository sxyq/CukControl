<a id="sym-powerchartview-powerchartview-axis-getter-sig1"></a>
# `PowerChartView.axis`

**签名：** `private var axis: PowerAxis { get }`<br>
**源码：** [PowerChartView.swift:60–62](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L60-L62)

**职责：** 按当前显示端口及指标的最大值计算图表 Y 轴。
**结果：** PowerAxis。

**流程：** 对 shownPorts 归约取 maxima[metric.index][port] 最大值，并初始化 PowerAxis。 源码定位 L60–L62：<code>private var axis: PowerAxis { ⟶ PowerAxis(maximum: shownPorts.reduce(0) { max($0, projection.maxima[metric.index][$1]) })</code>
**状态 / 副作用：** 新建 PowerAxis 与刻度数组；不修改投影。
**边界：** shownPorts 为空时 maximum 为 0，PowerAxis 使用最小刻度。

## 闭包
[简单闭包锚点](axis/closures.md)

## 相关实现
- 被调者：[PowerChartView.axis.closure@poweraxis-maximum-shownports-reduce-0](axis/closures.md#sym-powerchartview-powerchartview-axis-closure-poweraxis-maximum-shownports-reduce-0-closure-sig1)
