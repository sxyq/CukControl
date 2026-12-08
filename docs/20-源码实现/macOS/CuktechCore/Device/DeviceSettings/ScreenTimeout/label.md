<a id="sym-devicesettings-screentimeout-label-getter-sig1"></a>
# `ScreenTimeout.label`

**签名：** `public var label: String { get }`<br>
**源码：** [DeviceSettings.swift:14–22](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L14-L22)

**职责：** 返回息屏选项短标签。
**结果：** 1/5/10/30 分或常亮文字；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 按 case 分支返回对应文本。
**边界：** rawValue 映射顺序与名称不一致，以 case 为准。
