<a id="sym-powerchartview-powerchartview-selectedreading-port-method-sig1"></a>
# `PowerChartView.selectedReading(port:)`

**签名：** `private func selectedReading(port: Int) -> PowerChartReading?`<br>
**源码：** [PowerChartView.swift:94–101](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L94-L101)

**职责：** 把总采样游标精确关联到当前指标/端口的读数点。
**结果：** PowerChartReading?；无选中点、端口缺测、轨迹无点或最近时间不完全相等时 nil。
**边界：** port 及 readingOrder 下标由 0...3 的 shownPorts/availablePorts 约束；缺测不插值。

```mermaid
flowchart TD
    N0["先检查 selected 与 at(port)"]
    N1["取得该端口实际采样时间"]
    N2["在当前 tracks[port] 中查最近点并要求时间严格相等"]
    N3["源码定位 L94–L101：<code>private func selectedReading(port: Int) -> PowerChartReading? { ⟶ guard let selected, sele"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at](selectedreading-port/closures/guard-let-index-nearestsampleindex-tracks-port-t.md#sym-powerchartview-powerchartview-selectedreading-port-closure-guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at-closure-sig1)

## 相关实现
- 调用者：[PowerChartView.plot](plot.md#sym-powerchartview-powerchartview-plot-getter-sig1)
- 被调者：[PowerChartView.selectedReading(port:).closure@guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at](selectedreading-port/closures/guard-let-index-nearestsampleindex-tracks-port-t.md#sym-powerchartview-powerchartview-selectedreading-port-closure-guard-let-index-nearestsampleindex-tracks-port-to-measuredtime-at-closure-sig1)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
