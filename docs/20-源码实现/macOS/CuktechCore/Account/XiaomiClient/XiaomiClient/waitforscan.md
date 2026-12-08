<a id="sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1"></a>
# `XiaomiClient.waitForScan(_:)`

**签名：** `public func waitForScan(_ ticket: QrTicket) async throws -> LoginResult`<br>
**源码：** [XiaomiClient.swift:257–296](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L257-L296)

**职责：** 在 TTL 内轮询扫码。
**结果：** 循环检查取消和 URL；网络错等 2 秒重试；非 200 过期；解析字段，凭据到达后 finishLogin；等待间隔 1 秒。
**状态 / 副作用：** 网络、Cookie/登录状态、日志与挂起。
**边界：** 到期抛 qrExpired；取消传播；非 200 立即结束。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["循环检查取消和 URL"]
    N1["网络错等 2 秒重试"]
    N2["非 200 过期"]
    N3["解析字段，凭据到达后 finishLogin"]
    N4["等待间隔 1 秒"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[XiaomiClient.finishLogin(_:)](finishlogin.md#sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1)
- 被调者：[XiaomiClient.hasValue(_:)](hasvalue.md#sym-xiaomiclient-xiaomiclient-hasvalue-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.parseFlatJson(_:)](parseflatjson.md#sym-xiaomiclient-xiaomiclient-parseflatjson-method-sig1)
- 被调者：[XiaomiClient.send(_:)](send.md#sym-xiaomiclient-xiaomiclient-send-method-sig1)
- 被调者：[XiaomiClient.sleep(_:)](sleep.md#sym-xiaomiclient-xiaomiclient-sleep-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.finishLogin(_:)"]
    THIS --> N0
    N1["XiaomiClient.hasValue(_:)"]
    THIS --> N1
    N2["XiaomiClient.log(_:)"]
    THIS --> N2
    N3["XiaomiClient.parseFlatJson(_:)"]
    THIS --> N3
    N4["XiaomiClient.send(_:)"]
    THIS --> N4
    N5["XiaomiClient.sleep(_:)"]
    THIS --> N5
    THIS["XiaomiClient.waitForScan(_:)"]
```

**需求：** [R-02](../../../../../../10-需求/产品需求索引.md)
