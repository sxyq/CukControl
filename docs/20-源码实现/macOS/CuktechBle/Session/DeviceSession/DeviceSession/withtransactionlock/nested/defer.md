<a id="sym-devicesession-devicesession-withtransactionlock-defer-nested-function-sig1"></a>
# `DeviceSession.withTransactionLock.$defer`

**签名：** `defer`<br>
**源码：** [DeviceSession.swift:751–753](../../../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L751-L753)

**职责：** 事务闭包结束后调用resumeNextTransactionWaiter释放串行锁。
**结果：** defer执行resumeNextTransactionWaiter()，无返回值。
**状态 / 副作用：** body成功或抛错退出时均放行下一项或清除busy。
**边界：** 保证事务锁不会因body错误而一直占用。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
