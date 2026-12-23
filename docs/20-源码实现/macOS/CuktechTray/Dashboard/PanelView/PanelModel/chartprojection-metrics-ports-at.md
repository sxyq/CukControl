<a id="sym-panelview-panelmodel-chartprojection-metrics-ports-at-method-sig1"></a>
# `PanelModel.chartProjection(metrics:ports:at:)`

**签名：** `func chartProjection(metrics: Set<Int> = Set(0..<5), ports: Set<Int> = Set(0..<4), at now: Double = PowerHistory.now) -> PowerChartProjection`<br>
**源码：** [PanelView.swift:207–211](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L207-L211)

**职责：** 将设备 ID、时间范围、指标、端口和单调时刻交给曲线缓存。综合图读取 W、V、A，单图只取当前指标；端口筛选独立于实体详情。
