<a id="sym-devicesettings-protocolcap-available-onport-method-sig1"></a>
# `ProtocolCap.available(onPort:)`

**签名：** `public static func available(onPort port: Int) -> [ProtocolCap]`<br>
**源码：** [DeviceSettings.swift:57–63](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L57-L63)

**职责：** 返回端口支持的协议能力集合。
**结果：** 1/2 为 PD/PPS/UFCS，3/4 为 UFCS/SCP，其他空数组；不抛错。；CSV 返回语义：[ProtocolCap]

**流程：** switch port 返回静态数组。
**状态 / 副作用：** 返回数组值。
**边界：** 端口索引不是 1…4 时返回空。

## 相关实现
- 调用者：[SettingsView.powerSection](../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection.md#sym-settingswindow-settingsview-powersection-getter-sig1)
- 调用者：[SettingsView.powerSection.closure@section](../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection/closures/section.md#sym-settingswindow-settingsview-powersection-closure-section-closure-sig1)
- 调用者：[SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self](../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection/closures/section-foreach-1-4-id-self.md#sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-sig1)
- 调用者：[SettingsView.powerSection.closure@section.closure@foreach-1-4-id-self.closure@hstack-spacing-5](../../../../CuktechTray/Settings/SettingsWindow/SettingsView/powersection/closures/foreach-1-4-id-self-hstack-spacing-5.md#sym-settingswindow-settingsview-powersection-closure-section-closure-foreach-1-4-id-self-closure-hstack-spacing-5-closure-sig1)

**测试：** [testAvailableCapsPerPort · DeviceSettingsTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift)
