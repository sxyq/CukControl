<a id="sym-devicesession-devicesession-dropconnection-method-sig1"></a>
# `DeviceSession.dropConnection()`

**签名：** `private func dropConnection()`<br>
**源码：** [DeviceSession.swift:128–132](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L128-L132)

**职责：** 清MibleSession并关闭连接，但保留CBMibleLink供重用。
**状态 / 副作用：** 清当前协议通知回调；保留link与其log/disconnect handler。
**边界：** 新连接继续复用同一个central。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["mible=nil"]
    N1["清link.onNotification"]
    N2["link.shutdown"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 调用者：[DeviceSession.reconnectNow()](reconnectnow.md#sym-devicesession-devicesession-reconnectnow-method-sig1)
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.connectOnce()"]
    N0 --> THIS
    N1["DeviceSession.reconnectNow()"]
    N1 --> THIS
    N2["DeviceSession.start()"]
    N2 --> THIS
    THIS["DeviceSession.dropConnection()"]
```
