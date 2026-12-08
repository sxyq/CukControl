<a id="sym-devicesession-devicesession-connectonce-method-sig1"></a>
# `DeviceSession.connectOnce()`

**签名：** `private func connectOnce() async throws`<br>
**源码：** [DeviceSession.swift:160–200](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L160-L200)

**职责：** 连接GATT、尽力读取固件并完成MibleSession认证。
**状态 / 副作用：** 替换mible、安装回调并更新snapshot；固件读取失败只留下nil。
**边界：** 每个await后检查Task取消、running及link/session对象身份。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["拆旧连接并发布连接中"]
    N1["获取link"]
    N2["connect"]
    N3["检查取消/running/对象身份"]
    N4["try?读取固件"]
    N5["构造MibleSession并安装trace/push/notification回调"]
    N6["发布认证中"]
    N7["authenticate"]
    N8["复核取消/session"]
    N9["保存外设UUID、耗时及已连接快照"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
    N8 --> N9
```

## 闭包
- [session-trace](connectonce/closures/session-trace.md#sym-devicesession-devicesession-connectonce-closure-session-trace-closure-sig1)
- [session-onpush](connectonce/closures/session-onpush.md#sym-devicesession-devicesession-connectonce-closure-session-onpush-closure-sig1)
- [l-onnotification](connectonce/closures/l-onnotification.md#sym-devicesession-devicesession-connectonce-closure-l-onnotification-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)
- 被调者：[DeviceSession.connectOnce().closure@l-onnotification](connectonce/closures/l-onnotification.md#sym-devicesession-devicesession-connectonce-closure-l-onnotification-closure-sig1)
- 被调者：[DeviceSession.connectOnce().closure@session-onpush](connectonce/closures/session-onpush.md#sym-devicesession-devicesession-connectonce-closure-session-onpush-closure-sig1)
- 被调者：[DeviceSession.connectOnce().closure@session-trace](connectonce/closures/session-trace.md#sym-devicesession-devicesession-connectonce-closure-session-trace-closure-sig1)
- 被调者：[DeviceSession.dropConnection()](dropconnection.md#sym-devicesession-devicesession-dropconnection-method-sig1)
- 被调者：[DeviceSession.handlePush(_:from:)](handlepush-from.md#sym-devicesession-devicesession-handlepush-from-method-sig1)
- 被调者：[DeviceSession.linkOrCreate()](linkorcreate.md#sym-devicesession-devicesession-linkorcreate-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.publish(status:connected:error:)](publish-status-connected-error.md#sym-devicesession-devicesession-publish-status-connected-error-method-sig1)
- 被调者：[DeviceSession.rememberPeripheral(_:from:)](rememberperipheral-from.md#sym-devicesession-devicesession-rememberperipheral-from-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.start()"]
    N0 --> THIS
    N1["DeviceSession.dropConnection()"]
    THIS --> N1
    N2["DeviceSession.handlePush(_:from:)"]
    THIS --> N2
    N3["DeviceSession.linkOrCreate()"]
    THIS --> N3
    N4["DeviceSession.log(_:)"]
    THIS --> N4
    N5["DeviceSession.publish(status:connected:error:)"]
    THIS --> N5
    N6["DeviceSession.rememberPeripheral(_:from:)"]
    THIS --> N6
    THIS["DeviceSession.connectOnce()"]
```

**需求：** [R-03](../../../../../../10-需求/产品需求索引.md)
