<a id="sym-xiaomiclient-loginresult-init-userid-ssecurity-servicetoken-region-initializer-sig1"></a>
# `LoginResult.init(userId:ssecurity:serviceToken:region:)`

**签名：** `public init(userId: String, ssecurity: String, serviceToken: String, region: String?)`<br>
**源码：** [XiaomiClient.swift:30–35](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L30-L35)

**职责：** 保存登录凭据。
**结果：** 逐项赋值。
**状态 / 副作用：** 只初始化值，含敏感 serviceToken。
**边界：** 不校验凭据；O(1)。
**并发：** 同步 actor 隔离实现。
