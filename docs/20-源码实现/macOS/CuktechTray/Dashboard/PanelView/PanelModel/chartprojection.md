<a id="sym-panelview-panelmodel-chartprojection-method-sig1"></a>
# `PanelModel.chartProjection()`

**签名：** `func chartProjection() -> PowerChartProjection`<br>
**源码：** [PanelView.swift:190–193](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L190-L193)

**职责：** 获取当前时间范围对应的曲线读数并利用缓存。
**结果：** PowerChartProjection。

**流程：** 调用 chartProjectionCache.projection(for:deviceID:seconds:)。
**状态 / 副作用：** 缓存命中时复用；未命中时更新缓存。
**边界：** history 由 history getter 选择；seconds 来自用户配置。
