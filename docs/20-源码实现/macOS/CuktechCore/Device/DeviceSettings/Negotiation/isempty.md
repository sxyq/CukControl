<a id="sym-devicesettings-negotiation-isempty-getter-sig1"></a>
# `Negotiation.isEmpty`

**签名：** `public var isEmpty: Bool { get }`<br>
**源码：** [DeviceSettings.swift:99–99](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L99-L99)

**职责：** 判断协议与功率是否均为空。
**结果：** 两者同时为 0 返回 true。；CSV 返回语义：Void (implicit)

**流程：** 布尔比较。
**边界：** 一项非零即 false。
