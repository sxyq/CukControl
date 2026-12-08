<a id="sym-devicesession-devicesession-applyportswitch-method-sig1"></a>
# `DeviceSession.applyPortSwitch(_:)`

**签名：** `private func applyPortSwitch(_ mask: UInt32)`<br>
**源码：** [DeviceSession.swift:384–392](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L384-L392)

**职责：** 更新低四位开关掩码及各口enabled状态。
**状态 / 副作用：** 更新snapshot及回调。
**边界：** 高四位丢弃。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["revision递增"]
    N1["mask&0x0F"]
    N2["遍历四口写enabled"]
    N3["调用onSnapshot"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[DeviceSession.refreshPortSwitch(from:)](refreshportswitch-from.md#sym-devicesession-devicesession-refreshportswitch-from-method-sig1)
- 调用者：[DeviceSession.setPortSwitch(_:enabled:deadline:)](setportswitch-enabled-deadline.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.refreshPortSwitch(from:)"]
    N0 --> THIS
    N1["DeviceSession.setPortSwitch(_:enabled:deadline:)"]
    N1 --> THIS
    THIS["DeviceSession.applyPortSwitch(_:)"]
```
