<a id="sym-devicesettings-protocolcap-label-getter-sig1"></a>
# `ProtocolCap.label`

**签名：** `public var label: String { get }`<br>
**源码：** [DeviceSettings.swift:47–54](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L47-L54)

**职责：** 把能力 enum 映射为 UI 名称。
**结果：** PD/PPS/UFCS/SCP。；CSV 返回语义：Void (implicit)

**流程：** switch case 返回字符串。
**边界：** 覆盖四个 enum case。
