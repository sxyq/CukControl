<a id="sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1"></a>
# `XiaomiClient.buildDevice(_:region:)`

**签名：** `private func buildDevice(_ raw: RawDevice, region: String) async -> MiDevice`<br>
**源码：** [XiaomiClient.swift:530–564](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L530-L564)

**职责：** 从原始设备构造 MiDevice。
**结果：** 先取列表 token；仅候选设备再取 beacon key；校验 24 字符；读取在线状态并组装。
**状态 / 副作用：** 候选设备会请求网络；日志。
**边界：** 不抛错，token 获取异常被 try? 忽略。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["先取列表 token"]
    N1["仅候选设备再取 beacon key"]
    N2["校验 24 字符"]
    N3["读取在线状态并组装"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 被调者：[XiaomiClient.fetchBeaconKeyToken(region:did:)](fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[MiCrypto.keyToHex(_:)](../../../Protocol/Crypto/MiCrypto/MiCrypto/keytohex.md#sym-micrypto-micrypto-keytohex-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.devices()"]
    N0 --> THIS
    N1["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
    THIS --> N1
    N2["XiaomiClient.log(_:)"]
    THIS --> N2
    N3["MiCrypto.keyToHex(_:)"]
    THIS --> N3
    THIS["XiaomiClient.buildDevice(_:region:)"]
```
