<a id="sym-devicesession-devicesession-setsnapshothandler-method-sig1"></a>
# `DeviceSession.setSnapshotHandler(_:)`

**签名：** `public func setSnapshotHandler(_ handler: ((DeviceSnapshot) -> Void)?)`<br>
**源码：** [DeviceSession.swift:52–52](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L52-L52)

**职责：** 安装或清除快照回调。
**结果：** 无返回值。

**流程：** 直接赋值onSnapshot。
**状态 / 副作用：** 替换回调引用。
**边界：** nil表示清除。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
