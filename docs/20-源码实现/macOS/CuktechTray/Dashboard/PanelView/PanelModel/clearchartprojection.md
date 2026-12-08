<a id="sym-panelview-panelmodel-clearchartprojection-method-sig1"></a>
# `PanelModel.clearChartProjection()`

**签名：** `func clearChartProjection()`<br>
**源码：** [PanelView.swift:194–194](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L194-L194)

**职责：** 清空图表转换缓存。

**流程：** chartProjectionCache.clear()。
**状态 / 副作用：** 释放缓存投影引用。
**边界：** 重复清除维持空缓存。
