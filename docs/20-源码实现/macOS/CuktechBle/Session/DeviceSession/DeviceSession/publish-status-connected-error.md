<a id="sym-devicesession-devicesession-publish-status-connected-error-method-sig1"></a>
# `DeviceSession.publish(status:connected:error:)`

**签名：** `private func publish(status: String, connected: Bool, error: String?)`<br>
**源码：** [DeviceSession.swift:778–791](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L778-L791)

**职责：** 更新连接状态快照并通知上层。
**状态 / 副作用：** 替换snapshot并同步调用onSnapshot。
**边界：** 断开会清端口数据有效标记。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["复制snapshot并更新状态"]
    N1["断开时四口hasData=false/idle=true"]
    N2["保存并回调"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 调用者：[DeviceSession.handleDisconnect(_:_:)](handledisconnect.md#sym-devicesession-devicesession-handledisconnect-method-sig1)
- 调用者：[DeviceSession.reconnectNow()](reconnectnow.md#sym-devicesession-devicesession-reconnectnow-method-sig1)
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.connectOnce()"]
    N0 --> THIS
    N1["DeviceSession.handleDisconnect(_:_:)"]
    N1 --> THIS
    N2["DeviceSession.reconnectNow()"]
    N2 --> THIS
    N3["DeviceSession.start()"]
    N3 --> THIS
    THIS["DeviceSession.publish(status:connected:error:)"]
```
