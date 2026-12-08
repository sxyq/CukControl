<a id="sym-devicesettings-negotiation-text-getter-sig1"></a>
# `Negotiation.text`

**签名：** `public var text: String { get }`<br>
**源码：** [DeviceSettings.swift:102–106](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L102-L106)

**职责：** 显示协议名与功率。
**结果：** code=0 为破折号；否则名称，watts>0 时附 W。；CSV 返回语义：Void (implicit)

**流程：** 调用 ChargeProtocol.name；按 watts 决定是否拼数值。
**状态 / 副作用：** 分配字符串。
**边界：** 功率为 0 时仅名称。

## 相关实现
- 被调者：[ChargeProtocol.name(_:)](../ChargeProtocol/name.md#sym-devicesettings-chargeprotocol-name-method-sig1)
