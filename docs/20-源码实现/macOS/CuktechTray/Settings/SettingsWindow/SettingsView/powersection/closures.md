# `SettingsView.powerSection.closure@section` 的简单闭包

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-value-s-usbalowcurrent-enabled-enabled-s-usbalowcurrent-nil-closure-sig1"></a>
### `value s usbalowcurrent enabled enabled s usbalowcurrent nil`

**源码：** [SettingsWindow.swift:256–258](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L256-L258)
**触发：** 用户激活对应设置芯片/按钮时调用。<br>
**行为：** 把 USB-A 小电流 Bool 传给 model.setUSBLowCurrent。
**捕获：** 读取 model 及当前 item、port 或 cap。

<a id="sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-hstack-spacing-5-closure-foreach-protocolcap-available-onport-port-id-rawvalue-closure-enabled-enabled-on-nil-closure-sig1"></a>
### `enabled enabled on nil`

**源码：** [SettingsWindow.swift:278–280](../../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L278-L280)
**触发：** 用户激活对应设置芯片/按钮时调用。<br>
**行为：** 点击协议芯片时取反当前状态并调用 model.setProtocol。
**捕获：** 读取 model 及当前 item、port 或 cap。
