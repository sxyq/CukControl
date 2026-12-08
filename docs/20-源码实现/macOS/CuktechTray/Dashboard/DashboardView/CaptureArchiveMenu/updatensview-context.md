<a id="sym-dashboardview-capturearchivemenu-updatensview-context-method-sig1"></a>
# `CaptureArchiveMenu.updateNSView(_:context:)`

**签名：** `func updateNSView(_ view: NSPopUpButton, context: Context)`<br>
**源码：** [DashboardView.swift:272–274](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L272-L274)

**职责：** 向既存 coordinator 推送最新 representable 值。

**流程：** 赋 context.coordinator.parent = self。
**状态 / 副作用：** 替换 coordinator.parent。
**边界：** 按钮菜单对象不重建。
