<a id="sym-devicesession-devicesession-refreshportswitch-from-method-sig1"></a>
# `DeviceSession.refreshPortSwitch(from:)`

**签名：** `private func refreshPortSwitch(from session: MibleSession) async`<br>
**源码：** [DeviceSession.swift:227–241](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L227-L241)

**职责：** 空开关push后GET PIID16并更新掩码。
**状态 / 副作用：** 成功时更新开关位与snapshot。
**边界：** urgent操作、断连、会话替换、无效响应均不更新。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["检查urgent/session/auth/connected"]
    N1["后台锁中再检查"]
    N2["GET"]
    N3["复核对象与响应后applyPortSwitch"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [guard-let-message-try-await-withtransactionlock-urgent-false](refreshportswitch-from/closures/guard-let-message-try-await-withtransactionlock.md#sym-devicesession-devicesession-refreshportswitch-from-closure-guard-let-message-try-await-withtransactionlock-urgent-false-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.handlePush(_:from:)](handlepush-from.md#sym-devicesession-devicesession-handlepush-from-method-sig1)
- 被调者：[DeviceSession.applyPortSwitch(_:)](applyportswitch.md#sym-devicesession-devicesession-applyportswitch-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
- 被调者：[DeviceSession.refreshPortSwitch(from:).closure@guard-let-message-try-await-withtransactionlock-urgent-false](refreshportswitch-from/closures/guard-let-message-try-await-withtransactionlock.md#sym-devicesession-devicesession-refreshportswitch-from-closure-guard-let-message-try-await-withtransactionlock-urgent-false-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.handlePush(_:from:)"]
    N0 --> THIS
    N1["DeviceSession.applyPortSwitch(_:)"]
    THIS --> N1
    N2["DeviceSession.log(_:)"]
    THIS --> N2
    N3["DeviceSession.withTransactionLock"]
    THIS --> N3
    THIS["DeviceSession.refreshPortSwitch(from:)"]
```
