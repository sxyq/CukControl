<a id="sym-devicesession-devicesession-setpollinterval-method-sig1"></a>
# `DeviceSession.setPollInterval(_:)`

**签名：** `public func setPollInterval(_ v: TimeInterval)`<br>
**源码：** [DeviceSession.swift:50–50](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L50-L50)

**职责：** 把轮询间隔限制到0.5–10秒后保存。

**流程：** min(10,max(0.5,v))后赋给pollInterval。
**状态 / 副作用：** 影响后续sleep时长。
**边界：** 非有限输入无专门分支。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
