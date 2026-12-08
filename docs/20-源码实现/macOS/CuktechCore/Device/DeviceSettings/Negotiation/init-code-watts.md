<a id="sym-devicesettings-negotiation-init-code-watts-initializer-sig1"></a>
# `Negotiation.init(code:watts:)`

**签名：** `public init(code: Int, watts: Int)`<br>
**源码：** [DeviceSettings.swift:94–97](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L94-L97)

**职责：** 保存设备协商协议码与瓦数。
**结果：** Negotiation；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 逐字段赋值。
**状态 / 副作用：** 仅建值。
**边界：** 不检查负数或码范围。
