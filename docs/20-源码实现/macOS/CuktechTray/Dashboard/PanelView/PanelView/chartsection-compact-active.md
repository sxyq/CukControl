<a id="sym-panelview-panelview-chartsection-compact-active-method-sig1"></a>
# `PanelView.chartSection(compact:active:)`

**签名：** `private func chartSection(compact: Bool, active: Bool = true) -> some View`<br>
**源码：** [PanelView.swift:777–791](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L777-L791)

**职责：** 时间菜单更新 `chartSeconds`，图表按设备地址区分视图身份。常规监测区仅在监测进度大于零且窗口可见时启用图表；紧凑面板沿用默认启用状态。
