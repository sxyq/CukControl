<a id="sym-devicesession-devicesession-setlanguage-method-sig1"></a>
# `DeviceSession.setLanguage(_:)`

**签名：** `public func setLanguage(_ value: Int) async throws`<br>
**源码：** [DeviceSession.swift:505–509](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L505-L509)

**职责：** 设置语言。

**流程：** 调用writeSetting(PIID 13, strict:true)；成功后写deviceSettings.language。
**状态 / 副作用：** 成功后更新deviceSettings.language。
**边界：** 只接受0或1。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)
