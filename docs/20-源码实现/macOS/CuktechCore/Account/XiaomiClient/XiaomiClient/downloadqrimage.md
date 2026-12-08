<a id="sym-xiaomiclient-xiaomiclient-downloadqrimage-method-sig1"></a>
# `XiaomiClient.downloadQrImage(_:)`

**签名：** `public func downloadQrImage(_ ticket: QrTicket) async throws -> Data`<br>
**源码：** [XiaomiClient.swift:243–252](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L243-L252)

**职责：** 下载二维码字节。
**结果：** 校验 URL、GET、要求 200 和非空 body 后返回。
**状态 / 副作用：** 网络、日志。
**边界：** 不解析图像格式；失败抛错误。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

## 相关实现
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.send(_:)](send.md#sym-xiaomiclient-xiaomiclient-send-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.log(_:)"]
    THIS --> N0
    N1["XiaomiClient.send(_:)"]
    THIS --> N1
    THIS["XiaomiClient.downloadQrImage(_:)"]
```

**测试：** [testLoginThenListDevices · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
