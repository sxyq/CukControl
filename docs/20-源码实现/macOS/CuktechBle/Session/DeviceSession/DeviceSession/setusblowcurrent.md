<a id="sym-devicesession-devicesession-setusblowcurrent-method-sig1"></a>
# `DeviceSession.setUSBLowCurrent(_:)`

**签名：** `public func setUSBLowCurrent(_ on: Bool) async throws`<br>
**源码：** [DeviceSession.swift:500–503](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L500-L503)

**职责：** 设置USB-A小电流。

**流程：** 调用writeSetting(PIID 15, strict:true)；成功后写deviceSettings.usbALowCurrent。
**状态 / 副作用：** 成功后更新deviceSettings.usbALowCurrent。
**边界：** 无单独范围判断。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)
