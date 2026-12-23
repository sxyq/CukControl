<a id="sym-powerhistory-powerhistory-chartoutput-port-windowstart-maximumgap-method-sig1"></a>
# `PowerHistory.chartOutput(port:windowStart:maximumGap:)`

**签名：** `public func chartOutput(port: Int, windowStart: Double, maximumGap: Double? = nil) -> (cumulative: [CaptureOutputPoint], baselineWh: Double, baselineMAh: Double)`<br>
**源码：** [PowerHistory.swift:287–320](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L287-L320)

**职责：** 返回该端口累计曲线，并计算 windowStart 对应的 Wh 与 mAh 基线。
**结果：** 提取样本并累计；乱序数据线性求窗前积分；有序数据二分定位并切割跨窗区间。
**状态 / 副作用：** 分配样本/累计点。
**边界：** Wh/mAh；只处理内存历史。

```mermaid
flowchart TD
    A[按端口提取原始样本] --> B[累计完整样本序列]
    B --> C{样本时间有序}
    C -->|否| D[按原邻接顺序线性积分至 windowStart]
    C -->|是| E[二分查找窗口起点]
    E --> F{起点落在相邻样本之间}
    F -->|是| G[积分跨窗部分作为基线]
    F -->|否| H[使用起点之前的累计量]
    D --> I[返回累计曲线与窗口基线]
    G --> I
    H --> I
```

## 相关实现
- 调用者：[PowerHistory.chartProjection(_:at:metrics:ports:)](chartprojection-at-metrics-ports.md#sym-powerhistory-powerhistory-chartprojection-at-metrics-ports-method-sig1)
- 被调者：[PowerHistory.portSamples(_:includingPrevious:)](portsamples-includingprevious.md#sym-powerhistory-powerhistory-portsamples-includingprevious-method-sig1)

```mermaid
flowchart LR
    N0["PowerHistory.chartProjection(_:at:metrics:ports:)"]
    N0 --> THIS
    N1["PowerHistory.portSamples(_:includingPrevious:)"]
    THIS --> N1
    THIS["PowerHistory.chartOutput(port:windowStart:maximumGap:)"]
```

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
