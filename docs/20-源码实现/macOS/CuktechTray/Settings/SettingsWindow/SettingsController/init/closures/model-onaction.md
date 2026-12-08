<a id="sym-settingswindow-settingscontroller-init-closure-model-onaction-closure-sig1"></a>
# `model onaction`

**源码：** [SettingsWindow.swift:474–474](../../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L474-L474)
**触发：** SettingsModel 发出 onAction 时同步调用。<br>
**行为：** 将 SettingsModel.onAction 转发给 perform，并弱捕获控制器。
**捕获：** [weak self] 捕获 SettingsController。
