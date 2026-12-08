<a id="sym-devicesession-devicesession-writesetting-piid-value-name-strict-defer-nested-function-sig1"></a>
# `DeviceSession.writeSetting(piid:value:name:strict:).$defer`

**签名：** `defer`<br>
**源码：** [DeviceSession.swift:566–566](../../../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L566-L566)

**职责：** 在退出时将urgentControlCount减一。
**结果：** defer在成功、错误或取消退出时执行递减。
**状态 / 副作用：** 释放urgent控制计数。
**边界：** 设置事务整个执行期间计数有效。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
