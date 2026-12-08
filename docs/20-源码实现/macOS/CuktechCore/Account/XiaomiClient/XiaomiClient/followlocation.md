<a id="sym-xiaomiclient-xiaomiclient-followlocation-method-sig1"></a>
# `XiaomiClient.followLocation(_:)`

**签名：** `private func followLocation(_ start: String) async throws -> (status: Int, token: String)`<br>
**源码：** [XiaomiClient.swift:338–363](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L338-L363)

**职责：** 手工跟随至多十次重定向。
**结果：** 逐跳设请求头并发送；解析相对 location；终点取该响应 serviceToken。
**状态 / 副作用：** 网络和 Cookie 更新。
**边界：** 超过十跳返回 429/空 token；非法 URL 抛错。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["逐跳设请求头并发送"]
    N1["解析相对 location"]
    N2["终点取该响应 serviceToken"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 调用者：[XiaomiClient.finishLogin(_:)](finishlogin.md#sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1)
- 被调者：[XiaomiClient.cookie(_:)](cookie.md#sym-xiaomiclient-xiaomiclient-cookie-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)
- 被调者：[XiaomiClient.send(_:)](send.md#sym-xiaomiclient-xiaomiclient-send-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.devices()"]
    N0 --> THIS
    N1["XiaomiClient.finishLogin(_:)"]
    N1 --> THIS
    N2["XiaomiClient.cookie(_:)"]
    THIS --> N2
    N3["XiaomiClient.log(_:)"]
    THIS --> N3
    N4["XiaomiClient.send(_:)"]
    THIS --> N4
    THIS["XiaomiClient.followLocation(_:)"]
```
