<a id="sym-powerchartview-powerchartview-shownports-getter-sig1"></a>
# `PowerChartView.shownPorts`

**签名：** `private var shownPorts: [Int] { get }`<br>
**源码：** [PowerChartView.swift:52–56](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PowerChartView.swift#L52-L56)

**职责：** 按焦点端口、合并历史与用户可见集合确定实际绘制的端口序列。
**结果：** [Int]；返回 availablePorts 的原有顺序子集。
**状态 / 副作用：** 无；新建结果数组。
**边界：** visiblePorts 可为空集合；focusedPort 无值时从 availablePorts 开始。

```mermaid
flowchart TD
    N0["焦点端口映射为 0 基索引"]
    N1["共享历史且焦点≥3 时显示索引 2、3"]
    N2["visiblePorts 优先，否则使用初始集合"]
    N3["按 availablePorts 过滤"]
    N4["源码定位 L52–L56：<code>private var shownPorts: [Int] { ⟶ let initial = focusedPort.map { $0 >= 3 && hasSharedHisto"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](shownports/closures.md)
- [return-availableports-filter](shownports/closures/return-availableports-filter.md#sym-powerchartview-powerchartview-shownports-closure-return-availableports-filter-closure-sig1)

## 相关实现
- 被调者：[PowerChartView.shownPorts.closure@let-initial-focusedport-map](shownports/closures.md#sym-powerchartview-powerchartview-shownports-closure-let-initial-focusedport-map-closure-sig1)
- 被调者：[PowerChartView.shownPorts.closure@return-availableports-filter](shownports/closures/return-availableports-filter.md#sym-powerchartview-powerchartview-shownports-closure-return-availableports-filter-closure-sig1)
