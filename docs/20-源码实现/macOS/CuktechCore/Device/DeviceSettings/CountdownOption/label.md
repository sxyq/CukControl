<a id="sym-devicesettings-countdownoption-label-method-sig1"></a>
# `CountdownOption.label(_:)`

**签名：** `public static func label(_ minutes: Int) -> String`<br>
**源码：** [DeviceSettings.swift:146–154](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L146-L154)

**职责：** 显示倒计时分钟选项。
**结果：** 0/60/120/240 为关闭/1/2/4 小时，其他为分钟文本。；CSV 返回语义：String

**流程：** switch 处理固定项，否则插值。
**状态 / 副作用：** 分配字符串。
**边界：** 接受任意整数，不作限幅。

## 相关实现
- 调用者：[SettingsView.popUpCountdown(port:current:)](../../../../CuktechTray/Settings/SettingsWindow/SettingsView/popupcountdown-port-current.md#sym-settingswindow-settingsview-popupcountdown-port-current-method-sig1)

**测试：** [testCountdownLabels · DeviceSettingsTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift)
