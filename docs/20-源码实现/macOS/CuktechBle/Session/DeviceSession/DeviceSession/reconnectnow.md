<a id="sym-devicesession-devicesession-reconnectnow-method-sig1"></a>
# `DeviceSession.reconnectNow()`

**签名：** `public func reconnectNow()`<br>
**源码：** [DeviceSession.swift:108–111](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L108-L111)

**职责：** 让主循环尽快进入重连，不创建新central。

**流程：** dropConnection后publish连接中状态。
**状态 / 副作用：** 清mible及通知handler，保留link对象。
**边界：** 实际connect由start循环执行。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.dropConnection()](dropconnection.md#sym-devicesession-devicesession-dropconnection-method-sig1)
- 被调者：[DeviceSession.publish(status:connected:error:)](publish-status-connected-error.md#sym-devicesession-devicesession-publish-status-connected-error-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.dropConnection()"]
    THIS --> N0
    N1["DeviceSession.publish(status:connected:error:)"]
    THIS --> N1
    THIS["DeviceSession.reconnectNow()"]
```
