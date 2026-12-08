<a id="sym-powerhistory-powerhistory-add-at-maximumgap-method-sig1"></a>
# `PowerHistory.add(_:at:maximumGap:)`

**签名：** `public mutating func add(_ snap: DeviceSnapshot, at t: Double, maximumGap: Double = .infinity)`<br>
**源码：** [PowerHistory.swift:104–135](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L104-L135)

**职责：** 按时间顺序接收设备快照；先处理时钟回退与断线边界，再做节流、样本提取和容量维护。
**边界：** 时间秒；重复 sampledAt 不生成有效样本。

```mermaid
flowchart TD
    A[快照与单调时间 t] --> B{t < lastT}
    B -->|是| C[清空历史与端口采样状态]
    B -->|否| D[判定断线边界]
    C --> D
    D --> E{非边界且间隔小于 minStep}
    E -->|是| R[返回，不追加]
    E -->|否| F[按四端口筛选新鲜有效读数]
    F --> G[追加 PowerPoint 并更新 revision]
    G --> H{有效点数超过 capacity}
    H -->|是| I[推进 firstPoint；达到阈值时压缩数组]
    H -->|否| J[保留当前存储]
    I --> K[更新 lastT]
    J --> K
```

## 闭包
[简单闭包锚点](add-at-maximumgap/closures.md)
- [let-samples-capturesample-0-4-map](add-at-maximumgap/closures/let-samples-capturesample-0-4-map.md#sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-samples-capturesample-0-4-map-closure-sig1)

## 相关实现
- 调用者：[PowerHistory.add(_:maximumGap:)](add-maximumgap.md#sym-powerhistory-powerhistory-add-maximumgap-method-sig1)
- 被调者：[PowerHistory.add(_:at:maximumGap:).closure@let-connectionboundary-snap-connected-points-last-watts-allsatisfy](add-at-maximumgap/closures.md#sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-connectionboundary-snap-connected-points-last-watts-allsatisfy-closure-sig1)
- 被调者：[PowerHistory.add(_:at:maximumGap:).closure@let-samples-capturesample-0-4-map](add-at-maximumgap/closures/let-samples-capturesample-0-4-map.md#sym-powerhistory-powerhistory-add-at-maximumgap-closure-let-samples-capturesample-0-4-map-closure-sig1)
- 被调者：[PowerHistory.add(_:at:maximumGap:).closure@points-append-powerpoint-t-t-watts-samples-map](add-at-maximumgap/closures.md#sym-powerhistory-powerhistory-add-at-maximumgap-closure-points-append-powerpoint-t-t-watts-samples-map-closure-sig1)
- 被调者：[PowerHistory.clear()](clear.md#sym-powerhistory-powerhistory-clear-method-sig1)

```mermaid
flowchart LR
    N0["PowerHistory.add(_:maximumGap:)"]
    N0 --> THIS
    N1["PowerHistory.clear()"]
    THIS --> N1
    THIS["PowerHistory.add(_:at:maximumGap:)"]
```

**需求：** [R-05](../../../../../../10-需求/产品需求索引.md)
