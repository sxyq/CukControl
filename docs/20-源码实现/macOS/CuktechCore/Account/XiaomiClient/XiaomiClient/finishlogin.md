<a id="sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1"></a>
# `XiaomiClient.finishLogin(_:)`

**签名：** `private func finishLogin(_ fields: [String: String]) async throws -> LoginResult`<br>
**源码：** [XiaomiClient.swift:298–334](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L298-L334)

**职责：** 校验扫码凭据并获取 serviceToken。
**结果：** 验证 userId/ssecurity；更新 actor 状态；跟随 location；检查取消；按 Cookie 字段回退取 token。
**状态 / 副作用：** 改变登录/location 状态并发请求。
**边界：** location 非取消错误记录后继续；缺 token 抛 login。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["验证 userId/ssecurity"]
    N1["更新 actor 状态"]
    N2["跟随 location"]
    N3["检查取消"]
    N4["按 Cookie 字段回退取 token"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[XiaomiClient.waitForScan(_:)](waitforscan.md#sym-xiaomiclient-xiaomiclient-waitforscan-method-sig1)
- 被调者：[XiaomiClient.cookie(_:)](cookie.md#sym-xiaomiclient-xiaomiclient-cookie-method-sig1)
- 被调者：[XiaomiClient.followLocation(_:)](followlocation.md#sym-xiaomiclient-xiaomiclient-followlocation-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.waitForScan(_:)"]
    N0 --> THIS
    N1["XiaomiClient.cookie(_:)"]
    THIS --> N1
    N2["XiaomiClient.followLocation(_:)"]
    THIS --> N2
    N3["XiaomiClient.log(_:)"]
    THIS --> N3
    THIS["XiaomiClient.finishLogin(_:)"]
```
