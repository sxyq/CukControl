<a id="sym-xiaomiclient-midevice-init-did-name-model-mac-tokenhex-tokensource-iscuktech-isonline-initializer-sig1"></a>
# `MiDevice.init(did:name:model:mac:tokenHex:tokenSource:isCuktech:isOnline:)`

**签名：** `public init(did: String, name: String, model: String, mac: String, tokenHex: String?, tokenSource: String, isCuktech: Bool, isOnline: Bool)`<br>
**源码：** [XiaomiClient.swift:49–59](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L49-L59)

**职责：** 建立设备与 BLE 凭据模型。
**结果：** 逐项赋值。
**状态 / 副作用：** 只初始化值。
**边界：** token 合法性由 hasToken 判断；O(1)。
**并发：** 同步 actor 隔离实现。
