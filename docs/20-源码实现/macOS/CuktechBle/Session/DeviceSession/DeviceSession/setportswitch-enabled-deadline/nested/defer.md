<a id="sym-devicesession-devicesession-setportswitch-enabled-deadline-defer-nested-function-sig1"></a>
# `DeviceSession.setPortSwitch(_:enabled:deadline:).$defer`

**签名：** `defer`<br>
**源码：** [DeviceSession.swift:332–332](../../../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L332-L332)

**职责：** 在退出时将urgentControlCount减一。
**结果：** defer在成功、错误或取消退出时执行递减。
**状态 / 副作用：** 释放urgent控制计数，不调用额外函数。
**边界：** 计数在控制闭包整个等待/执行期间保持增加。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
