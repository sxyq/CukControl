<a id="sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-initializer-sig1"></a>
# `PowerChartView.init(model:compact:focusedPort:onSelectPort:)`

**签名：** `init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, onSelectPort: @escaping (Int?) -> Void = { _ in })`<br>
**源码：** [PowerChartView.swift:68–88](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L68-L88)

**职责：** 绑定 PanelModel，冻结本次窗口投影及图表坐标时间映射。
**结果：** 初始化 PowerChartView；不抛错。
**状态 / 副作用：** 读取并保留 projection 快照、排序布尔表及端口名称；不修改 PanelModel。
**边界：** 投影值在本实例中固定；chartSeconds 改变时 SwiftUI 根据状态重建/更新。

```mermaid
flowchart TD
    N0["建立 ObservedObject"]
    N1["读取 chartSeconds、connected 和 model.chartProjection"]
    N2["按每轨相邻时间检查排序"]
    N3["保存 now 与 wallClockOffset"]
    N4["构造端口索引和名称"]
    N5["源码定位 L68–L88：<code>init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil, ⟶ onSelectPort: @es"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](init-model-compact-focusedport-onselectport/closures.md)
- [readingorder-projection-readings-map](init-model-compact-focusedport-onselectport/closures/readingorder-projection-readings-map.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-readingorder-projection-readings-map-closure-sig1)

## 相关实现
- 调用者：[PowerChartView.plot](plot.md#sym-powerchartview-powerchartview-plot-getter-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@portnames-1-4-map](init-model-compact-focusedport-onselectport/closures.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-portnames-1-4-map-closure-sig1)
- 被调者：[PowerChartView.init(model:compact:focusedPort:onSelectPort:).closure@readingorder-projection-readings-map](init-model-compact-focusedport-onselectport/closures/readingorder-projection-readings-map.md#sym-powerchartview-powerchartview-init-model-compact-focusedport-onselectport-closure-readingorder-projection-readings-map-closure-sig1)

```mermaid
flowchart LR
    N0["PowerChartView.plot"]
    N0 --> THIS
    N1["PortData.portName(_:)"]
    THIS --> N1
    THIS["PowerChartView.init(model:compact:focusedPort:onSelectPort:)"]
```

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
