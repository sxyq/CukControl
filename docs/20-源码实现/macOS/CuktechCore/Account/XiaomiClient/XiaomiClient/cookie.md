<a id="sym-xiaomiclient-xiaomiclient-cookie-method-sig1"></a>
# `XiaomiClient.cookie(_:)`

**签名：** `private func cookie(_ name: String) -> String?`<br>
**源码：** [XiaomiClient.swift:176–179](../../../../../../../src/macos/Sources/CuktechCore/Account/XiaomiClient.swift#L176-L179)

**职责：** 读取非空 Cookie。
**结果：** 按名称查字典，过滤空串。
**边界：** 缺失/空值 nil。
**并发：** 同步 actor 隔离实现。

## 相关实现
- 调用者：[XiaomiClient.devices()](devices.md#sym-xiaomiclient-xiaomiclient-devices-method-sig1)
- 调用者：[XiaomiClient.finishLogin(_:)](finishlogin.md#sym-xiaomiclient-xiaomiclient-finishlogin-method-sig1)
- 调用者：[XiaomiClient.followLocation(_:)](followlocation.md#sym-xiaomiclient-xiaomiclient-followlocation-method-sig1)

```mermaid
flowchart LR
    N0["XiaomiClient.devices()"]
    N0 --> THIS
    N1["XiaomiClient.finishLogin(_:)"]
    N1 --> THIS
    N2["XiaomiClient.followLocation(_:)"]
    N2 --> THIS
    THIS["XiaomiClient.cookie(_:)"]
```
