<a id="sym-powerchartview-powerchartview-body-getter-sig1"></a>
# `PowerChartView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [PowerChartView.swift:103–126](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L103-L126)

**职责：** 组装指标切换、端口图例、趋势图、选区清除，并清理投影缓存。
**状态 / 副作用：** 图例按钮回调、@ViewState 变化；消失时调用 model.clearChartProjection。
**边界：** compact 隐藏指标与图例；投影缓存清除时机为视图消失。

## 闭包
[简单闭包锚点](body/closures.md)
- [vstack-alignment-leading-spacing-12](body/closures/vstack-alignment-leading-spacing-12.md#sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1)

## 相关实现
- 被调者：[PowerChartView.body.closure@onchange-of-focusedport](body/closures.md#sym-powerchartview-powerchartview-body-closure-onchange-of-focusedport-closure-sig1)
- 被调者：[PowerChartView.body.closure@onchange-of-seconds](body/closures.md#sym-powerchartview-powerchartview-body-closure-onchange-of-seconds-closure-sig1)
- 被调者：[PowerChartView.body.closure@ondisappear](body/closures.md#sym-powerchartview-powerchartview-body-closure-ondisappear-closure-sig1)
- 被调者：[PowerChartView.body.closure@vstack-alignment-leading-spacing-12](body/closures/vstack-alignment-leading-spacing-12.md#sym-powerchartview-powerchartview-body-closure-vstack-alignment-leading-spacing-12-closure-sig1)
- 被调者：[PowerChartView.legendButton(_:port:color:)](legendbutton-port-color.md#sym-powerchartview-powerchartview-legendbutton-port-color-method-sig1)
- 被调者：[PowerChartView.metricButton(_:)](metricbutton.md#sym-powerchartview-powerchartview-metricbutton-method-sig1)

```mermaid
flowchart LR
    N0["PowerChartView.legendButton(_:port:color:)"]
    THIS --> N0
    N1["PowerChartView.metricButton(_:)"]
    THIS --> N1
    THIS["PowerChartView.body"]
```
