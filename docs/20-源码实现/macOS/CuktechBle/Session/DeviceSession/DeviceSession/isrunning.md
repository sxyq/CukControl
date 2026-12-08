<a id="sym-devicesession-devicesession-isrunning-method-sig1"></a>
# `DeviceSession.isRunning()`

**签名：** `public func isRunning() -> Bool`<br>
**源码：** [DeviceSession.swift:47–47](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L47-L47)

**职责：** 读取会话主循环运行标志。
**结果：** 返回Bool；不抛错。

**流程：** 返回running。
**状态 / 副作用：** 只读状态。
**边界：** running不表示链路已连接。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
