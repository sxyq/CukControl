<a id="sym-powerchartview-livemetric-index-getter-sig1"></a>
# `LiveMetric.index`

**签名：** `var index: Int { get }`<br>
**源码：** [PowerChartView.swift:8–8](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L8-L8)

**职责：** 将图表指标映射到 projection.readings 的 0...4 维度。
**结果：** Int；功率、电压、电流、能量、电量依次为 0...4。
**边界：** 仅支持 LiveMetric 声明的五个 case。

```mermaid
flowchart TD
    N0["按 case 返回固定索引"]
    N1["源码定位 L8–L8：<code>var index: Int { switch self { case .power: 0"]
    N2["case .voltage: 1"]
    N3["case .current: 2"]
    N4["case .energy: 3"]
    N5["case .charge: 4 } }</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```
