<a id="sym-panelview-panelmodel-setchartseconds-method-sig1"></a>
# `PanelModel.setChartSeconds(_:)`

**签名：** `func setChartSeconds(_ value: Int)`<br>
**源码：** [PanelView.swift:179–182](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L179-L182)

**职责：** 更新曲线可见时间范围并转发持久化回调。

**流程：** 赋 chartSeconds；调用 onChartSecondsChanged。
**状态 / 副作用：** 更新 Published 值，外层可能保存设置。
**边界：** 预设 60/300/900/1800 秒。
**并发：** UI 主线程。
