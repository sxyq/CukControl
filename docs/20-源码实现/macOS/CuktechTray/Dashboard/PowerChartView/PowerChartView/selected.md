<a id="sym-powerchartview-powerchartview-selected-getter-sig1"></a>
# `PowerChartView.selected`

**签名：** `private var selected: PowerPoint? { get }`<br>
**源码：** [PowerChartView.swift:90–92](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L90-L92)

**职责：** 根据 selectedTime 找出最接近的总采样点。
**结果：** PowerPoint?；selectedTime 为空或 points 为空时 nil。

**流程：** 对 selectedTime 执行 flatMap，再用 nearestSampleIndex 在有序 points 中找 t 最近点。 源码定位 L90–L92：<code>private var selected: PowerPoint? { ⟶ selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map { points[$0] } }</code>
**边界：** selectedTime 落在采样边界外时取首/末样本。

## 闭包
[简单闭包锚点](selected/closures.md)

## 相关实现
- 被调者：[PowerChartView.selected.closure@selectedtime-flatmap](selected/closures.md#sym-powerchartview-powerchartview-selected-closure-selectedtime-flatmap-closure-sig1)
