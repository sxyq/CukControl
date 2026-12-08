<a id="sym-xiaomiclient-xiaomiclient-pickregion-method-sig1"></a>
# `XiaomiClient.pickRegion()`

**签名：** `private func pickRegion() async throws -> (region: String, homes: JSONValue)?`<br>
**源码：** [XiaomiClient.swift:464–481](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L464-L481)

**职责：** 逐区探测 gethome。
**结果：** 按 regionOrder 请求；code=0 保存 server 并返回；普通失败记录后继续，取消传播。
**状态 / 副作用：** 网络、server、日志。
**边界：** 全部失败 nil；串行。
**并发：** actor 隔离异步方法；await 期间可重入，状态仍 actor 隔离。

```mermaid
flowchart TD
    N0["按 regionOrder 请求"]
    N1["code=0 保存 server 并返回"]
    N2["普通失败记录后继续，取消传播"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 被调者：[XiaomiClient.callApi(region:path:dataJson:)](callapi-region-path-datajson.md#sym-xiaomiclient-xiaomiclient-callapi-region-path-datajson-method-sig1)
- 被调者：[XiaomiClient.isCodeZero(_:)](iscodezero.md#sym-xiaomiclient-xiaomiclient-iscodezero-method-sig1)
- 被调者：[XiaomiClient.log(_:)](log.md#sym-xiaomiclient-xiaomiclient-log-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.devices()"]
    N0 --> THIS
    N1["XiaomiClient.callApi(region:path:dataJson:)"]
    THIS --> N1
    N2["XiaomiClient.isCodeZero(_:)"]
    THIS --> N2
    N3["XiaomiClient.log(_:)"]
    THIS --> N3
    THIS["XiaomiClient.pickRegion()"]
```
