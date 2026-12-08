<a id="sym-powerchartview-powerchartview-metricbutton-method-sig1"></a>
# `PowerChartView.metricButton(_:)`

**签名：** `private func metricButton(_ item: LiveMetric) -> some View`<br>
**源码：** [PowerChartView.swift:128–135](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L128-L135)

**职责：** 生成单个指标切换按钮。
**状态 / 副作用：** 点击时写 metric 与 selectedRange。
**边界：** 不清空 selectedTime；其余交互由 body 的 onChange 管理。

## 闭包
[简单闭包锚点](metricbutton/closures.md)
- [button-metric-item-selectedrange-nil-label](metricbutton/closures/button-metric-item-selectedrange-nil-label.md#sym-powerchartview-powerchartview-metricbutton-closure-button-metric-item-selectedrange-nil-label-closure-sig1)

## 相关实现
- 调用者：[PowerChartView.body](body.md#sym-powerchartview-powerchartview-body-getter-sig1)
- 被调者：[PowerChartView.metricButton(_:).closure@button](metricbutton/closures.md#sym-powerchartview-powerchartview-metricbutton-closure-button-closure-sig1)
