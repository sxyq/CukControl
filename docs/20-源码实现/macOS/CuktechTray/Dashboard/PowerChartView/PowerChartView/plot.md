<a id="sym-powerchartview-powerchartview-plot-getter-sig1"></a>
# `PowerChartView.plot`

**签名：** `private var plot: some View { get }`<br>
**源码：** [PowerChartView.swift:166](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L166)

**职责：** 生成 Charts 绘图、轴、游标标注、连续悬停选择及无数据提示。
**状态 / 副作用：** 连续悬停更新 selectedTime；Charts 绘制只读 projection。
**边界：** 未显示悬停游标时显示新样本点；compact 隐藏选择标注/最新点；缺读数时隐藏坐标轴。

**孤立采样：** 按端口轨迹索引遍历；当前点前后都没有同 segment 的相邻点时添加 PointMark，使仅含一个读数的采样段可见。圆点大小为 compact 9、普通 16；LineMark 继续使用 point.series 划分连续采样段，单口非能量/电量指标保留 AreaMark。

## 闭包
[简单闭包锚点](plot/closures.md)
- [return-chart](plot/closures/return-chart.md#sym-powerchartview-powerchartview-plot-closure-return-chart-closure-sig1)
- [chartyaxis](plot/closures/chartyaxis.md#sym-powerchartview-powerchartview-plot-closure-chartyaxis-closure-sig1)
- [chartxaxis](plot/closures/chartxaxis.md#sym-powerchartview-powerchartview-plot-closure-chartxaxis-closure-sig1)
- [chartoverlay](plot/closures/chartoverlay.md#sym-powerchartview-powerchartview-plot-closure-chartoverlay-closure-sig1)
- [overlay](plot/closures/overlay.md#sym-powerchartview-powerchartview-plot-closure-overlay-closure-sig1)

## 相关实现
- 被调者：[PowerChartView.init(model:compact:focusedPort:onSelectPort:)](init-model-compact-focusedport-onselectport.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-initializer-sig1)
- 被调者：[PowerChartView.plot.closure@chartoverlay](plot/closures/chartoverlay.md#sym-powerchartview-powerchartview-plot-closure-chartoverlay-closure-sig1)
- 被调者：[PowerChartView.plot.closure@chartplotstyle](plot/closures.md#sym-powerchartview-powerchartview-plot-closure-chartplotstyle-closure-sig1)
- 被调者：[PowerChartView.plot.closure@chartxaxis](plot/closures/chartxaxis.md#sym-powerchartview-powerchartview-plot-closure-chartxaxis-closure-sig1)
- 被调者：[PowerChartView.plot.closure@chartyaxis](plot/closures/chartyaxis.md#sym-powerchartview-powerchartview-plot-closure-chartyaxis-closure-sig1)
- 被调者：[PowerChartView.plot.closure@chartyaxislabel](plot/closures.md#sym-powerchartview-powerchartview-plot-closure-chartyaxislabel-closure-sig1)
- 被调者：[PowerChartView.plot.closure@let-hasreadings-shownports-contains](plot/closures.md#sym-powerchartview-powerchartview-plot-closure-let-hasreadings-shownports-contains-closure-sig1)
- 被调者：[PowerChartView.plot.closure@overlay](plot/closures/overlay.md#sym-powerchartview-powerchartview-plot-closure-overlay-closure-sig1)
- 被调者：[PowerChartView.plot.closure@return-chart](plot/closures/return-chart.md#sym-powerchartview-powerchartview-plot-closure-return-chart-closure-sig1)
- 被调者：[PowerChartView.selectedReading(port:)](selectedreading-port.md#sym-powerchartview-powerchartview-selectedreading-port-method-sig1)

```mermaid
flowchart LR
    N0["PowerChartView.init(model:compact:focusedPort:onSelectPort:)"]
    THIS --> N0
    N1["PowerChartView.selectedReading(port:)"]
    THIS --> N1
    THIS["PowerChartView.plot"]
```
