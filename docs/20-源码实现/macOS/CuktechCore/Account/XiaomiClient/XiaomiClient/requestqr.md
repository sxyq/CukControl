<a id="sym-xiaomiclient-xiaomiclient-requestqr-method-sig1"></a>
# `XiaomiClient.requestQr()`

**签名：** `public func requestQr() async throws -> QrTicket`<br>
**源码：** [XiaomiClient.swift:213–229](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L213-L229)

**职责：** 申请扫码票据。
**结果：** 生成/校验 URL、GET、要求 200、解析 qr/lp、解析 TTL 并构造结果。
**状态 / 副作用：** 网络、Cookie、日志。
**边界：** URL/HTTP/字段错误抛 XiaomiError。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

## 相关实现
- 被调者：[XiaomiClient.buildQrRequestURL(millis:)](buildqrrequesturl-millis.md#sym-xiaomiclient-xiaomiclient-buildqrrequesturl-millis-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.parseFlatJson(_:)](parseflatjson.md#sym-xiaomiclient-xiaomiclient-parseflatjson-method-sig1)
- 被调者：[XiaomiClient.parseTTL(_:)](parsettl.md#sym-xiaomiclient-xiaomiclient-parsettl-method-sig1)
- 被调者：[XiaomiClient.send(_:)](send.md#sym-xiaomiclient-xiaomiclient-send-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.buildQrRequestURL(millis:)"]
    THIS --> N0
    N1["XiaomiClient.log(_:)"]
    THIS --> N1
    N2["XiaomiClient.parseFlatJson(_:)"]
    THIS --> N2
    N3["XiaomiClient.parseTTL(_:)"]
    THIS --> N3
    N4["XiaomiClient.send(_:)"]
    THIS --> N4
    THIS["XiaomiClient.requestQr()"]
```

**需求：** [R-02](../../../../../../10-需求/产品需求索引.md)
