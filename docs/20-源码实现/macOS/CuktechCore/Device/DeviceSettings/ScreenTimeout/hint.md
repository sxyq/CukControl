<a id="sym-devicesettings-screentimeout-hint-getter-sig1"></a>
# `ScreenTimeout.hint`

**签名：** `public var hint: String { get }`<br>
**源码：** [DeviceSettings.swift:25–30](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L25-L30)

**职责：** 提供熄屏行为提示。
**结果：** 常亮给固定风险提示；其他 case 拼 label 与时长说明。；CSV 返回语义：Void (implicit)

**流程：** 对 always 特判；其余用 label 插值。
**状态 / 副作用：** 分配字符串。
**边界：** always 与其它 case 文案不同。
