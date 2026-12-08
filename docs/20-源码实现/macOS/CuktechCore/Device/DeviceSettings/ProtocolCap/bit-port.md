<a id="sym-devicesettings-protocolcap-bit-port-method-sig1"></a>
# `ProtocolCap.bit(port:)`

**签名：** `public func bit(port: Int) -> UInt32?`<br>
**源码：** [DeviceSettings.swift:66–80](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L66-L80)

**职责：** 求 PIID 21 协议能力位偏移。
**结果：** 支持组合返回 bit；其他 nil。；CSV 返回语义：UInt32?

**流程：** 按 (port,self) 枚举组合映射 0/1/2、8/9/10、16/17、24/25。
**边界：** 仅表内组合支持；保留位未映为能力 case。

**测试：** [testProtocolCapBitsMatchProtocolDoc · DeviceSettingsTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift)
