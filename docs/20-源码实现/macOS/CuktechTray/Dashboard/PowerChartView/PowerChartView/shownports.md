<a id="sym-powerchartview-powerchartview-shownports-getter-sig1"></a>
# `PowerChartView.shownPorts`

**签名：** `private var shownPorts: [Int] { get }`<br>
**源码：** [PowerChartView.swift:51](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L51)

**职责：** 按 focusedPort 确定全部或单口曲线。
**结果：** focusedPort 为 nil 时返回 availablePorts，否则返回 `[focusedPort - 1]`，采用 0 基索引。
**状态 / 副作用：** 无；新建结果数组。
**边界：** 外部端口编号使用 1...4；C3 或 A 聚焦时各显示自身曲线。

## 相关实现
- 调用者：[PowerChartView.legendButton(_:port:color:)](legendbutton-port-color.md#sym-powerchartview-powerchartview-legendbutton-port-color-method-sig1)
- 调用者：[PowerChartView.plot](plot.md#sym-powerchartview-powerchartview-plot-getter-sig1)
