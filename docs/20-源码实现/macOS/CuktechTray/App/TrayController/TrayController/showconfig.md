<a id="sym-traycontroller-traycontroller-showconfig-method-sig1"></a>
# `TrayController.showConfig()`

**签名：** `@objc private func showConfig()`<br>
**源码：** [TrayController.swift:448–450](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L448-L450)

**职责：** 在 Finder 中选中配置文件。

**流程：** NSWorkspace.activateFileViewerSelecting([AppSettings.fileURL])。
**状态 / 副作用：** 请求 Finder 选择 config.json。
**边界：** 文件可能不存在。
