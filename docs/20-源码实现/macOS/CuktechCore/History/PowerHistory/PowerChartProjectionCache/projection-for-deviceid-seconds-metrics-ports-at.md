<a id="sym-powerhistory-powerchartprojectioncache-projection-for-deviceid-seconds-metrics-ports-at-method-sig1"></a>
# `PowerChartProjectionCache.projection(for:deviceID:seconds:metrics:ports:at:)`

**签名：** `public mutating func projection(for history: PowerHistory, deviceID: String?, seconds: Int, metrics: Set<Int> = Set(0..<5), ports: Set<Int> = Set(0..<4), at now: Double = PowerHistory.now) -> PowerChartProjection`<br>
**源码：** [PowerHistory.swift:625–636](../../../../../../../src/macos/Sources/CuktechCore/History/PowerHistory.swift#L625-L636)

**职责：** 缓存最近一次曲线结果。设备、历史修订、样本数、最新时刻、时间范围、当前整秒、指标集合和端口集合共同决定是否复用；空历史的修订记为 nil。未命中时调用 [PowerHistory.chartProjection(_:at:metrics:ports:)](../PowerHistory/chartprojection-at-metrics-ports.md)。
