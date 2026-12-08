<a id="sym-devicesettings-negotiation-split-method-sig1"></a>
# `Negotiation.split(_:)`

**签名：** `public static func split(_ v: UInt32) -> (high: Negotiation, low: Negotiation)`<br>
**源码：** [DeviceSettings.swift:109–117](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L109-L117)

**职责：** 拆解两路协议码与功率字节。
**结果：** 高低两份 Negotiation；不抛错，255 W 码转 0。；CSV 返回语义：(high: Negotiation, low: Negotiation)

**流程：** 右移/掩码取高协议、高功率、低协议、低功率，再分别初始化。
**状态 / 副作用：** 创建两值。
**边界：** 字节布局固定；无长度错误，因为输入已是 UInt32。

## 相关实现
- 调用者：[DeviceSession.reloadSettings()](../../../../CuktechBle/Session/DeviceSession/DeviceSession/reloadsettings.md#sym-devicesession-devicesession-reloadsettings-method-sig1)
- 调用者：[DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true](../../../../CuktechBle/Session/DeviceSession/DeviceSession/reloadsettings/closures/let-loaded-devicesettings-try-await-withtransact.md#sym-devicesession-devicesession-reloadsettings-closure-let-loaded-devicesettings-try-await-withtransactionlock-urgent-true-closure-sig1)

**测试：** [testNegotiationSplit · DeviceSettingsTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift)
