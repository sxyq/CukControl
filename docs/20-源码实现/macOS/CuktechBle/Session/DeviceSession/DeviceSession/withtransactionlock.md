<a id="sym-devicesession-devicesession-withtransactionlock-method-sig1"></a>
# `DeviceSession.withTransactionLock`

**签名：** `private func withTransactionLock<T>(urgent: Bool, startBefore: Date? = nil, _ body: () async throws -> T) async throws -> T`<br>
**源码：** [DeviceSession.swift:809–844](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L809-L844)

**职责：** 串行化跨await的MIoT事务，urgent队列先于后台队列。
**结果：** 返回body泛型值；传播body错误、取消和deadline超时。
**状态 / 副作用：** 维护transactionBusy及两类队列；锁覆盖整个异步body。
**边界：** 取消等待项以Task投递actor；deadline先约束获锁，SET另传writeDeadline。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["可选deadline期间每25ms等锁"]
    N1["创建UUID"]
    N2["取消handler+checked continuation"]
    N3["空闲即占锁，否则入urgent/background"]
    N4["获锁后defer放行下一项"]
    N5["检查取消再执行body"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [try-await-withtaskcancellationhandler](withtransactionlock/closures/try-await-withtaskcancellationhandler.md#sym-devicesession-devicesession-withtransactionlock-closure-try-await-withtaskcancellationhandler-closure-sig1)
- [oncancel](withtransactionlock/closures/oncancel.md#sym-devicesession-devicesession-withtransactionlock-closure-oncancel-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.refreshOnce()](refreshonce.md#sym-devicesession-devicesession-refreshonce-method-sig1)
- 调用者：[DeviceSession.refreshPortSwitch(from:)](refreshportswitch-from.md#sym-devicesession-devicesession-refreshportswitch-from-method-sig1)
- 调用者：[DeviceSession.reloadSettings()](reloadsettings.md#sym-devicesession-devicesession-reloadsettings-method-sig1)
- 调用者：[DeviceSession.runCapture(session:port:onUpdate:onFinish:)](runcapture-session-port-onupdate-onfinish.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-onfinish-method-sig1)
- 调用者：[DeviceSession.setPortSwitch(_:enabled:deadline:)](setportswitch-enabled-deadline.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1)
- 调用者：[DeviceSession.setProtocol(_:port:on:)](setprotocol-port-on.md#sym-devicesession-devicesession-setprotocol-port-on-method-sig1)
- 调用者：[DeviceSession.setSceneMode(_:)](setscenemode.md#sym-devicesession-devicesession-setscenemode-method-sig1)
- 调用者：[DeviceSession.writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)
- 被调者：[DeviceSession.cancelTransactionWaiter(_:)](canceltransactionwaiter.md#sym-devicesession-devicesession-canceltransactionwaiter-method-sig1)
- 被调者：[DeviceSession.resumeNextTransactionWaiter()](resumenexttransactionwaiter.md#sym-devicesession-devicesession-resumenexttransactionwaiter-method-sig1)
- 被调者：[DeviceSession.withTransactionLock.closure@oncancel](withtransactionlock/closures/oncancel.md#sym-devicesession-devicesession-withtransactionlock-closure-oncancel-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock.closure@try-await-withtaskcancellationhandler](withtransactionlock/closures/try-await-withtaskcancellationhandler.md#sym-devicesession-devicesession-withtransactionlock-closure-try-await-withtaskcancellationhandler-closure-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.refreshOnce()"]
    N0 --> THIS
    N1["DeviceSession.refreshPortSwitch(from:)"]
    N1 --> THIS
    N2["DeviceSession.reloadSettings()"]
    N2 --> THIS
    N3["DeviceSession.runCapture(session:port:onUpdate:onFinish:)"]
    N3 --> THIS
    N4["DeviceSession.setPortSwitch(_:enabled:deadline:)"]
    N4 --> THIS
    N5["DeviceSession.setProtocol(_:port:on:)"]
    N5 --> THIS
    N6["DeviceSession.setSceneMode(_:)"]
    N6 --> THIS
    N7["DeviceSession.writeSetting(piid:value:name:strict:)"]
    N7 --> THIS
    N8["DeviceSession.cancelTransactionWaiter(_:)"]
    THIS --> N8
    N9["DeviceSession.resumeNextTransactionWaiter()"]
    THIS --> N9
    THIS["DeviceSession.withTransactionLock"]
```
