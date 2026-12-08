<a id="sym-powerchartview-livemetric-unit-getter-sig1"></a>
# `LiveMetric.unit`

**签名：** `var unit: String { get }`<br>
**源码：** [PowerChartView.swift:7–7](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L7-L7)

**职责：** 返回当前指标的显示单位。
**结果：** String；固定映射 W、V、A、Wh、mAh。
**边界：** 枚举五个 case 均有显式分支。

```mermaid
flowchart TD
    N0["按 LiveMetric case 穷举返回对应单位"]
    N1["源码定位 L7–L7：<code>var unit: String { switch self { case .power: 'W'"]
    N2["case .voltage: 'V'"]
    N3["case .current: 'A'"]
    N4["case .energy: 'Wh'"]
    N5["case .charge: 'mAh' } }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```
