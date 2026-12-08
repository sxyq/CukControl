<a id="sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1"></a>
# `DeviceSession.setPortSwitch(_:enabled:deadline:)`

**签名：** `private func setPortSwitch(_ index: Int?, enabled: Bool, deadline: Date? = nil) async throws`<br>
**源码：** [DeviceSession.swift:324–382](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L324-L382)

**职责：** 执行端口开关读改写及最多四轮设备回读。
**状态 / 副作用：** 维护urgent计数/revision与snapshot。
**边界：** 初始掩码无应答时不写；最后读回失败时实际状态未知。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["验证连接及index"]
    N1["urgent计数/revision增加并defer"]
    N2["锁内GET当前掩码或生成全开/关掩码"]
    N3["SET PIID16"]
    N4["每700ms最多4次GET"]
    N5["应用读回值并比较最后成功与目标值"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [try-await-withtransactionlock-urgent-true-startbefore-deadline](setportswitch-enabled-deadline/closures/try-await-withtransactionlock-urgent-true-startb.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-closure-try-await-withtransactionlock-urgent-true-startbefore-deadline-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.closeScheduledPorts(_:deadline:)](closescheduledports-deadline.md#sym-devicesession-devicesession-closescheduledports-deadline-method-sig1)
- 调用者：[DeviceSession.setPortEnabled(_:_:)](setportenabled.md#sym-devicesession-devicesession-setportenabled-method-sig1)
- 被调者：[DeviceSession.applyPortSwitch(_:)](applyportswitch.md#sym-devicesession-devicesession-applyportswitch-method-sig1)
- 被调者：[DeviceSession.setPortSwitch(_:enabled:deadline:).closure@try-await-withtransactionlock-urgent-true-startbefore-deadline](setportswitch-enabled-deadline/closures/try-await-withtransactionlock-urgent-true-startb.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-closure-try-await-withtransactionlock-urgent-true-startbefore-deadline-closure-sig1)
- 被调者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.closeScheduledPorts(_:deadline:)"]
    N0 --> THIS
    N1["DeviceSession.setPortEnabled(_:_:)"]
    N1 --> THIS
    N2["DeviceSession.applyPortSwitch(_:)"]
    THIS --> N2
    N3["DeviceSession.withTransactionLock"]
    THIS --> N3
    THIS["DeviceSession.setPortSwitch(_:enabled:deadline:)"]
```
