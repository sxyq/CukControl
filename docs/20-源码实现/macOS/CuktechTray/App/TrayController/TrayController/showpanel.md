<a id="sym-traycontroller-traycontroller-showpanel-method-sig1"></a>
# `TrayController.showPanel()`

**签名：** `@objc private func showPanel()`<br>
**源码：** [TrayController.swift:350–352](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L350-L352)

**职责：** 切换功率面板。

**流程：** panel.toggle(relativeTo: statusItem.button)。
**状态 / 副作用：** 开关浮动面板。
**边界：** 定位锚点可选。
**并发：** AppKit 主线程。
