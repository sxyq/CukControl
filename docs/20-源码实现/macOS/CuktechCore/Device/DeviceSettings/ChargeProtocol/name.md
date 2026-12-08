<a id="sym-devicesettings-chargeprotocol-name-method-sig1"></a>
# `ChargeProtocol.name(_:)`

**签名：** `public static func name(_ code: Int) -> String`<br>
**源码：** [DeviceSettings.swift:122–139](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L122-L139)

**职责：** 把协议码映射成可读名称。
**结果：** 已知映射名；未知返回 0x 两位 hex。；CSV 返回语义：String

**流程：** switch 匹配 0…10 与 0x60/0x70/0x80，default 格式化。
**状态 / 副作用：** 分配文本。
**边界：** 原始码只兼容指定三值；其它保持 hex。

## 相关实现
- 调用者：[Negotiation.text](../Negotiation/text.md#sym-devicesettings-negotiation-text-getter-sig1)

**测试：** [testProtocolNames · DeviceSettingsTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/DeviceSettingsTests.swift)
