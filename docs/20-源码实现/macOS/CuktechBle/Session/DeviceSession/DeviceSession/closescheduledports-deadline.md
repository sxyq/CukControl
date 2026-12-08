<a id="sym-devicesession-devicesession-closescheduledports-deadline-method-sig1"></a>
# `DeviceSession.closeScheduledPorts(_:deadline:)`

**签名：** `public func closeScheduledPorts(_ index: Int?, deadline: Date) async throws`<br>
**源码：** [DeviceSession.swift:320–322](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L320-L322)

**职责：** 定时规则关闭指定端口或所有端口。

**流程：** 调用setPortSwitch(index,false,deadline)。
**状态 / 副作用：** 复用普通端口开关和snapshot更新。
**边界：** 通道忙至deadline时不发命令；nil写零掩码。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.setPortSwitch(_:enabled:deadline:)](setportswitch-enabled-deadline.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1)
