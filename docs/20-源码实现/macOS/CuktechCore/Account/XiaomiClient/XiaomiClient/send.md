<a id="sym-xiaomiclient-xiaomiclient-send-method-sig1"></a>
# `XiaomiClient.send(_:)`

**签名：** `private func send(_ request: HTTPRequest) async throws -> HTTPResponse`<br>
**源码：** [XiaomiClient.swift:156–174](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L156-L174)

**职责：** 发送请求并归一化错误、记录 Cookie。
**结果：** await transport.send；取消/XiaomiError 原样传播；其他错误转取消或 network；记录非空 Cookie。
**状态 / 副作用：** 更新 actor cookies。
**边界：** 不解释 HTTP 状态；空 Cookie 忽略。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["await transport.send"]
    N1["取消/XiaomiError 原样传播"]
    N2["其他错误转取消或 network"]
    N3["记录非空 Cookie"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 调用者：[XiaomiClient.downloadQrImage(_:)](downloadqrimage.md#sym-xiaomiclient-xiaomiclient-downloadqrimage-method-sig1)
- 调用者：[XiaomiClient.followLocation(_:)](followlocation.md#sym-xiaomiclient-xiaomiclient-followlocation-method-sig1)
- 调用者：[XiaomiClient.requestQr()](requestqr.md#sym-xiaomiclient-xiaomiclient-requestqr-method-sig1)
- 调用者：[XiaomiClient.waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.callApi(region:path:dataJson:)"]
    N0 --> THIS
    N1["XiaomiClient.downloadQrImage(_:)"]
    N1 --> THIS
    N2["XiaomiClient.followLocation(_:)"]
    N2 --> THIS
    N3["XiaomiClient.requestQr()"]
    N3 --> THIS
    N4["XiaomiClient.waitForScan(_:)"]
    N4 --> THIS
    THIS["XiaomiClient.send(_:)"]
```
