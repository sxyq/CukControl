<a id="sym-devicesession-devicesession-humanize-method-sig1"></a>
# `DeviceSession.humanize(_:)`

**签名：** `private func humanize(_ error: Error) -> String`<br>
**源码：** [DeviceSession.swift:806–810](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L806-L810)

**职责：** 选择链路错误、MIoT错误或localizedDescription作为显示文本。
**结果：** 返回String。

**流程：** 依次尝试CBLinkError、MibleError类型转换，否则返回localizedDescription。
**状态 / 副作用：** 只生成显示文本。
**边界：** 按实际动态类型分支。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)
