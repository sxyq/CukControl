<a id="sym-devicesettings-devicesettings-protocolon-port-method-sig1"></a>
# `DeviceSettings.protocolOn(_:port:)`

**签名：** `public func protocolOn(_ cap: ProtocolCap, port: Int) -> Bool?`<br>
**源码：** [DeviceSettings.swift:189–192](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L189-L192)

**职责：** 读取 PIID 21 中指定能力位状态。
**结果：** 未读取 flags 或不支持组合返回 nil；否则返回 bit 是否置位。；CSV 返回语义：Bool?

**流程：** guard 取 flags/bit；执行 UInt32 左移与 AND。
**边界：** 缺 flags 与不支持的 port 都是 nil，不视为 false。

**测试：** [testProtocolOnReadsFlags · DeviceSettingsTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift)
