<a id="sym-powerhistory-powerhistory-chartprojection-at-metrics-ports-method-sig1"></a>
# `PowerHistory.chartProjection(_:at:metrics:ports:)`

**签名：** `public func chartProjection(_ windowSeconds: Double, at now: Double? = nil, metrics: Set<Int> = Set(0..<5), ports: Set<Int> = Set(0..<4)) -> PowerChartProjection`<br>
**源码：** [PowerHistory.swift:322–450](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L322-L450)

**职责：** 窗口至少一秒。只展开请求的指标与端口，按 W、V、A、Wh、mAh 及四个端口排列。保留每点实测时间、有效间隔和分段边界，缺测与共用计量从属端口切段，真实零值保留。Wh 和 mAh 扣除窗口起点之前的累计量，跨起点的有效区间只取窗口内部分。

- [累计输出与起点积分](chartoutput-port-windowstart-maximumgap.md)
- [曲线缓存](../PowerChartProjectionCache/projection-for-deviceid-seconds-metrics-ports-at.md)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
