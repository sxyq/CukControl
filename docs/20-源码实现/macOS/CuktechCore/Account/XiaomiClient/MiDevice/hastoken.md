<a id="sym-xiaomiclient-midevice-hastoken-getter-sig1"></a>
# `MiDevice.hasToken`

**签名：** `public var hasToken: Bool { get }`<br>
**源码：** [XiaomiClient.swift:63–63](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L63-L63)

**职责：** 判断 tokenHex 长度是否 24。
**结果：** 可选链取 count 并比较。
**边界：** 只看字符数，不验证 hex；O(1)。
**并发：** 同步 actor 隔离实现。
