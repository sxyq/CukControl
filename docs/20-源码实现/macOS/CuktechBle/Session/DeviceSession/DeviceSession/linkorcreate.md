<a id="sym-devicesession-devicesession-linkorcreate-method-sig1"></a>
# `DeviceSession.linkOrCreate()`

**签名：** `private func linkOrCreate() -> CBMibleLink`<br>
**源码：** [DeviceSession.swift:135–149](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L135-L149)

**职责：** 返回现有link或创建并安装一次日志/断连闭包。
**结果：** 返回CBMibleLink。

**流程：** 已有link则同步preferredIdentifier并返回；否则创建、绑定onLog/onDisconnect、写入preferredIdentifier。
**状态 / 副作用：** 闭包弱捕获self/link，避免引用环。
**边界：** 每个session只持有一个可复用link。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 闭包
- [l-onlog](linkorcreate/closures/l-onlog.md#sym-devicesession-devicesession-linkorcreate-closure-l-onlog-closure-sig1)
- [l-ondisconnect](linkorcreate/closures/l-ondisconnect.md#sym-devicesession-devicesession-linkorcreate-closure-l-ondisconnect-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 被调者：[DeviceSession.handleDisconnect(_:_:)](handledisconnect.md#sym-devicesession-devicesession-handledisconnect-method-sig1)
- 被调者：[DeviceSession.handleLinkLog(_:_:)](handlelinklog.md#sym-devicesession-devicesession-handlelinklog-method-sig1)
- 被调者：[DeviceSession.linkOrCreate().closure@l-ondisconnect](linkorcreate/closures/l-ondisconnect.md#sym-devicesession-devicesession-linkorcreate-closure-l-ondisconnect-closure-sig1)
- 被调者：[DeviceSession.linkOrCreate().closure@l-onlog](linkorcreate/closures/l-onlog.md#sym-devicesession-devicesession-linkorcreate-closure-l-onlog-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.connectOnce()"]
    N0 --> THIS
    N1["DeviceSession.handleDisconnect(_:_:)"]
    THIS --> N1
    N2["DeviceSession.handleLinkLog(_:_:)"]
    THIS --> N2
    THIS["DeviceSession.linkOrCreate()"]
```
