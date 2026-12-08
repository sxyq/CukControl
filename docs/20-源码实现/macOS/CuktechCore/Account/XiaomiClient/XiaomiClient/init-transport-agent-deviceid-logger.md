<a id="sym-xiaomiclient-xiaomiclient-init-transport-agent-deviceid-logger-initializer-sig1"></a>
# `XiaomiClient.init(transport:agent:deviceId:logger:)`

**签名：** `public init( transport: HTTPTransport = URLSessionTransport(), agent: String = MiCrypto.generateAgent(), deviceId: String = MiCrypto.generateDeviceId(), logger: @escaping @Sendable (String) -> Void = { _ in } )`<br>
**源码：** [XiaomiClient.swift:134–144](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L134-L144)

**职责：** 注入传输、UA、设备 ID 和 logger。
**结果：** 保存参数；默认值创建 transport 和随机身份串。
**状态 / 副作用：** 初始化 actor。
**边界：** 状态 actor 隔离；同步初始化。
**并发：** 同步 actor 隔离实现。
