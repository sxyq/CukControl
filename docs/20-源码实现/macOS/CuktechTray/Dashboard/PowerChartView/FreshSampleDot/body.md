<a id="sym-powerchartview-freshsampledot-body-getter-sig1"></a>
# `FreshSampleDot.body`

**签名：** `var body: some View { get }`<br>
**源码：** [PowerChartView.swift:299–305](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L299-L305)

**职责：** 展示仅用于新功率采样点的短暂淡入圆点。
**状态 / 副作用：** 生命周期回调写 appeared。
**边界：** reduceMotion 时不加 easeOut 动画。

## 闭包
[简单闭包锚点](body/closures.md)

## 相关实现
- 被调者：[FreshSampleDot.body.closure@onappear](body/closures.md#sym-powerchartview-freshsampledot-body-closure-onappear-closure-sig1)
