<a id="sym-panelview-panelview-selectedportdetails-getter-sig1"></a>
# `PanelView.selectedPortDetails`

**签名：** `private var selectedPortDetails: some View { get }`<br>
**源码：** [PanelView.swift:415–420](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L415-L420)

**职责：** 显示当前选中端口详情。

**流程：** 创建 PortInspectorView；按 selectedPort 设置 identity、transition、animation。
**状态 / 副作用：** 仅依赖 selectedPort/model。
**边界：** selectedPort 由 PanelView 初始值 1。
