<a id="sym-devicesession-devicesession-reloadsettings-closure-let-loaded-devicesettings-try-await-withtransactionlock-urgent-true-get-nested-function-sig1"></a>
# `DeviceSession.reloadSettings().closure@let-loaded-devicesettings-try-await-withtransactionlock-urgent-true.get(_:)`

**签名：** `func get(_ piid: UInt16) async -> UInt32?`<br>
**源码：** [DeviceSession.swift:437–443](../../../../../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L437-L443)

**职责：** 对piid做单项GET，失败/换会话返回nil。
**结果：** 输入UInt16，输出UInt32?；try?使命令错误为nil。
**状态 / 副作用：** 输入UInt16，输出UInt32?；try?使命令错误为nil。
**边界：** 受父实现体的会话身份、任务取消和urgent队列状态约束。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
