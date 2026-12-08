<a id="sym-devicesession-devicesession-setloghandler-method-sig1"></a>
# `DeviceSession.setLogHandler(_:)`

**签名：** `public func setLogHandler(_ handler: ((String) -> Void)?)`<br>
**源码：** [DeviceSession.swift:51–51](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L51-L51)

**职责：** 安装或清除日志回调。
**结果：** 无返回值。

**流程：** 直接赋值onLog。
**状态 / 副作用：** 替换回调引用。
**边界：** nil表示清除。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
