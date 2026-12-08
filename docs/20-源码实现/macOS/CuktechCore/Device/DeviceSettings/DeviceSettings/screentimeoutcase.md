<a id="sym-devicesettings-devicesettings-screentimeoutcase-getter-sig1"></a>
# `DeviceSettings.screenTimeoutCase`

**签名：** `public var screenTimeoutCase: ScreenTimeout? { get }`<br>
**源码：** [DeviceSettings.swift:194–196](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L194-L196)

**职责：** 把原始息屏值映射为枚举。
**结果：** 合法 enum case 或 nil。；CSV 返回语义：Void (implicit)

**流程：** 对可选值 flatMap ScreenTimeout.init(rawValue:)。
**边界：** 未知整数保留为 nil。

## 相关实现
- 被调者：[DeviceSettings.init()](init.md#sym-devicesettings-devicesettings-init-initializer-sig1)
