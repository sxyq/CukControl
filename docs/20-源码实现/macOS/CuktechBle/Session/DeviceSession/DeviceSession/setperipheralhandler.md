<a id="sym-devicesession-devicesession-setperipheralhandler-method-sig1"></a>
# `DeviceSession.setPeripheralHandler(_:)`

**签名：** `public func setPeripheralHandler(_ handler: ((UUID) -> Void)?)`<br>
**源码：** [DeviceSession.swift:53–53](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L53-L53)

**职责：** 安装或清除外设UUID回调。
**结果：** 无返回值。

**流程：** 直接赋值onPeripheralIdentified。
**状态 / 副作用：** 替换回调引用。
**边界：** UUID变化时才触发。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
