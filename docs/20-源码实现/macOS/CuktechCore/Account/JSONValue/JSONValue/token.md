<a id="sym-jsonvalue-jsonvalue-token-method-sig1"></a>
# `JSONValue.token(_:)`

**签名：** `public static func token(_ raw: String?) -> String`<br>
**源码：** [JSONValue.swift:114–118](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L114-L118)

**职责：** 编码 JSON token。
**结果：** nil -> null；Int 可解析文本原样作为数字；其他文本 escape 加引号。
**状态 / 副作用：** 总返回 String。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

```mermaid
flowchart TD
    N0["nil -> null"]
    N1["Int 可解析文本原样作为数字"]
    N2["其他文本 escape 加引号"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[XiaomiClient.collectDevices(region:homes:)](../../XiaomiClient/XiaomiClient/collectdevices-region-homes.md#sym-xiaomiclient-xiaomiclient-collectdevices-region-homes-method-sig1)
- 调用者：[XiaomiClient.fetchBeaconKeyToken(region:did:)](../../XiaomiClient/XiaomiClient/fetchbeaconkeytoken-region-did.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1)
- 被调者：[JSONValue.escape(_:)](escape.md#sym-jsonvalue-jsonvalue-escape-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.collectDevices(region:homes:)"]
    N0 --> THIS
    N1["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
    N1 --> THIS
    N2["JSONValue.escape(_:)"]
    THIS --> N2
    THIS["JSONValue.token(_:)"]
```
