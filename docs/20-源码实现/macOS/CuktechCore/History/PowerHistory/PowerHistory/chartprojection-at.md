<a id="sym-powerhistory-powerhistory-chartprojection-at-method-sig1"></a>
# `PowerHistory.chartProjection(_:at:)`

**签名：** `public func chartProjection(_ windowSeconds: Double, at now: Double? = nil) -> PowerChartProjection`<br>
**源码：** [PowerHistory.swift:192–233](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L192-L233)

**职责：** 为四端口构造 W、V、A、Wh、mAh 五类图表读数、断段编号和最大值。
**结果：** 建立窗口点；逐端口构造 W/V/A readings、分段和 maxima；取 Wh/mAh 累计值并减窗口 baseline；记录共享状态。
**状态 / 副作用：** 分配多层数组。
**边界：** 窗口至少 1 秒；缺测切段。

```mermaid
flowchart TD
    A[确定窗口并取得 snapshot] --> B[逐端口遍历实时点]
    B --> C[检测相邻实测区间并维护分段]
    C --> D[追加 W、V、A readings 并更新 maxima]
    D --> E[计算该端口累计输出与窗口基线]
    E --> F{累计点位于窗口且有实测区间}
    F -->|否| G[缺测时推进分段，其余忽略]
    F -->|是| H[追加 Wh、mAh readings 并更新 maxima]
    G --> I[汇总点、读数、最大值及共享历史标志]
    H --> I
```

## 闭包
[简单闭包锚点](chartprojection-at/closures.md)

## 相关实现
- 被调者：[PowerHistory.chartOutput(port:windowStart:maximumGap:)](chartoutput-port-windowstart-maximumgap.md#sym-powerhistory-powerhistory-chartoutput-port-windowstart-maximumgap-method-sig1)
- 被调者：[PowerHistory.chartProjection(_:at:).closure@hassharedhistory-points-contains](chartprojection-at/closures.md#sym-powerhistory-powerhistory-chartprojection-at-closure-hassharedhistory-points-contains-closure-sig1)
- 被调者：[PowerHistory.snapshot(_:at:)](snapshot-at.md#sym-powerhistory-powerhistory-snapshot-at-method-sig1)

```mermaid
flowchart LR
    N0["PowerHistory.chartOutput(port:windowStart:maximumGap:)"]
    THIS --> N0
    N1["PowerHistory.snapshot(_:at:)"]
    THIS --> N1
    THIS["PowerHistory.chartProjection(_:at:)"]
```

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
