<a id="sym-panelview-panelview-selectedportdetails-getter-sig1"></a>
# `PanelView.selectedPortDetails`

**签名：** `private var selectedPortDetails: some View { get }`<br>
**源码：** [PanelView.swift:403](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L403)

**职责：** 显示当前选中端口详情。

**流程：** 创建 PortInspectorView，以 selectedPort 设置身份；切换端口时从右侧移动并淡入淡出，持续 0.18 秒，系统减动偏好下关闭动画。
**状态 / 副作用：** 仅依赖 selectedPort/model。
**边界：** selectedPort 由 PanelView 初始值 1。
