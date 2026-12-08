<a id="sym-devicesettings-devicesettings-languagename-getter-sig1"></a>
# `DeviceSettings.languageName`

**签名：** `public var languageName: String { get }`<br>
**源码：** [DeviceSettings.swift:198–204](../../../../../../../src/macos/Sources/CuktechCore/Device/DeviceSettings.swift#L198-L204)

**职责：** 把语言设备码转显示名。
**结果：** 0 English，1 中文，其余破折号。；CSV 返回语义：Void (implicit)

**流程：** switch optional。
**边界：** nil 与未知码共用破折号。
