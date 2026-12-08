<a id="sym-devicesession-devicesession-setportenabled-method-sig1"></a>
# `DeviceSession.setPortEnabled(_:_:)`

**签名：** `public func setPortEnabled(_ index: Int, _ enabled: Bool) async throws`<br>
**源码：** [DeviceSession.swift:315–317](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L315-L317)

**职责：** 设置单个0-based端口开关。

**流程：** 转调setPortSwitch(index,enabled,nil)。
**状态 / 副作用：** 读改写单一bit并确认回读。
**边界：** 仅接收0..3。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.setPortSwitch(_:enabled:deadline:)](setportswitch-enabled-deadline.md#sym-devicesession-devicesession-setportswitch-enabled-deadline-method-sig1)

**需求：** [R-06](../../../../../../10-需求/产品需求索引.md)
