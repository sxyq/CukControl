<a id="sym-xiaomiclient-qrticket-init-qrimageurl-pollurl-loginurl-ttl-initializer-sig1"></a>
# `QrTicket.init(qrImageURL:pollURL:loginURL:ttl:)`

**签名：** `public init(qrImageURL: String, pollURL: String, loginURL: String?, ttl: TimeInterval)`<br>
**源码：** [XiaomiClient.swift:15–20](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L15-L20)

**职责：** 保存扫码票据 URL 与 TTL。
**结果：** 逐项赋值。
**状态 / 副作用：** 只初始化值。
**边界：** 无校验；O(1)。
**并发：** 同步 actor 隔离实现。
