<a id="sym-devicesession-devicesession-setscreentimeout-method-sig1"></a>
# `DeviceSession.setScreenTimeout(_:)`

**签名：** `public func setScreenTimeout(_ value: Int) async throws`<br>
**源码：** [DeviceSession.swift:482–488](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L482-L488)

**职责：** 设置息屏时间。

**流程：** 调用writeSetting(PIID 6, strict:true)；成功后写deviceSettings.screenTimeout。
**状态 / 副作用：** 成功后更新deviceSettings.screenTimeout。
**边界：** 拒绝未列出的rawValue。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
