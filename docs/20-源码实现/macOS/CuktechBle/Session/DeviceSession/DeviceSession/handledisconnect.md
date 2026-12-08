<a id="sym-devicesession-devicesession-handledisconnect-method-sig1"></a>
# `DeviceSession.handleDisconnect(_:_:)`

**签名：** `private func handleDisconnect(_ source: CBMibleLink?, _ why: String)`<br>
**源码：** [DeviceSession.swift:243–247](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L243-L247)

**职责：** 处理当前link断连并发布错误状态。

**流程：** 过滤nil/旧link；记录原因并publish disconnected。
**状态 / 副作用：** 更新snapshot与界面回调。
**边界：** 不直接重连；start循环检测断连。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 调用者：[DeviceSession.linkOrCreate()](linkorcreate.md#sym-devicesession-devicesession-linkorcreate-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.publish(status:connected:error:)](publish-status-connected-error.md#sym-devicesession-devicesession-publish-status-connected-error-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.linkOrCreate()"]
    N0 --> THIS
    N1["DeviceSession.log(_:)"]
    THIS --> N1
    N2["DeviceSession.publish(status:connected:error:)"]
    THIS --> N2
    THIS["DeviceSession.handleDisconnect(_:_:)"]
```
