<a id="sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-method-sig1"></a>
# `XiaomiClient.fetchBeaconKeyToken(region:did:)`

**签名：** `public func fetchBeaconKeyToken(region: String, did: String) async throws -> String?`<br>
**源码：** [XiaomiClient.swift:568–583](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L568-L583)

**职责：** 从 beacon API 选 12 字节 token。
**结果：** 调用云 API；检 code/result；解析字段候选并记录长度；返回最佳项。
**状态 / 副作用：** 网络和日志。
**边界：** 响应不合格 nil。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["调用云 API"]
    N1["检 code/result"]
    N2["解析字段候选并记录长度"]
    N3["返回最佳项"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](fetchbeaconkeytoken-region-did/closures.md)

## 相关实现
- 调用者：[XiaomiClient.buildDevice(_:region:)](builddevice-region.md#sym-xiaomiclient-xiaomiclient-builddevice-region-method-sig1)
- 被调者：[JSONValue.token(_:)](../../JSONValue/JSONValue/token.md#sym-jsonvalue-jsonvalue-token-method-sig1)
- 被调者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[XiaomiClient.fetchBeaconKeyToken(region:did:).closure@let-summary-parsed-candidates-map](fetchbeaconkeytoken-region-did/closures.md#sym-xiaomiclient-xiaomiclient-fetchbeaconkeytoken-region-did-closure-let-summary-parsed-candidates-map-closure-sig1)
- 被调者：[XiaomiClient.isCodeZero(_:)](iscodezero.md#sym-xiaomiclient-xiaomiclient-iscodezero-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.parseFields(_:)](parsefields.md#sym-xiaomiclient-xiaomiclient-parsefields-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.buildDevice(_:region:)"]
    N0 --> THIS
    N1["JSONValue.token(_:)"]
    THIS --> N1
    N2["XiaomiClient.callApi(region:path:dataJson:)"]
    THIS --> N2
    N3["XiaomiClient.isCodeZero(_:)"]
    THIS --> N3
    N4["XiaomiClient.log(_:)"]
    THIS --> N4
    N5["XiaomiClient.parseFields(_:)"]
    THIS --> N5
    THIS["XiaomiClient.fetchBeaconKeyToken(region:did:)"]
```

**需求：** [R-02](../../../../../../10-需求/产品需求索引.md)
