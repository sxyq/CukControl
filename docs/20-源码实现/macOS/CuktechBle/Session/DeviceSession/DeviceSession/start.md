<a id="sym-devicesession-devicesession-start-method-sig1"></a>
# `DeviceSession.start()`

**签名：** `public func start() async`<br>
**源码：** [DeviceSession.swift:55–95](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L55-L95)

**职责：** 运行连接、认证、轮询和自动重连循环。
**状态 / 副作用：** 维护running/failures/snapshot；stop后退出。
**边界：** 认证退避5/10/20/40/80秒；其他错误2/4/8秒；正常断连0.8秒。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["防重复/取消"]
    N1["设running、清failures"]
    N2["循环connectOnce"]
    N3["成功后清failures"]
    N4["连接中按pollInterval刷新"]
    N5["断开拆连接并等0.8秒"]
    N6["异常时拆连接、递增失败数、humanize/publish/log、算退避并sleep"]
    N7["结束记录日志"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 相关实现
- 被调者：[DeviceSession.backoffSeconds(_:error:)](backoffseconds-error.md#sym-devicesession-devicesession-backoffseconds-error-method-sig1)
- 被调者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 被调者：[DeviceSession.dropConnection()](dropconnection.md#sym-devicesession-devicesession-dropconnection-method-sig1)
- 被调者：[DeviceSession.humanize(_:)](humanize.md#sym-devicesession-devicesession-humanize-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.publish(status:connected:error:)](publish-status-connected-error.md#sym-devicesession-devicesession-publish-status-connected-error-method-sig1)
- 被调者：[DeviceSession.refreshOnce()](refreshonce.md#sym-devicesession-devicesession-refreshonce-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.backoffSeconds(_:error:)"]
    THIS --> N0
    N1["DeviceSession.connectOnce()"]
    THIS --> N1
    N2["DeviceSession.dropConnection()"]
    THIS --> N2
    N3["DeviceSession.humanize(_:)"]
    THIS --> N3
    N4["DeviceSession.log(_:)"]
    THIS --> N4
    N5["DeviceSession.publish(status:connected:error:)"]
    THIS --> N5
    N6["DeviceSession.refreshOnce()"]
    THIS --> N6
    THIS["DeviceSession.start()"]
```
