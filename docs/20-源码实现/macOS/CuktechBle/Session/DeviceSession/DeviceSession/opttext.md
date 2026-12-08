<a id="sym-devicesession-devicesession-opttext-method-sig1"></a>
# `DeviceSession.optText`

**签名：** `private func optText<T>(_ v: T?) -> String`<br>
**源码：** [DeviceSession.swift:480–480](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L480-L480)

**职责：** 格式化可选设置值供日志显示。
**结果：** 返回字符串；nil变问号。

**流程：** 非nil执行插值；nil返回`?`。
**状态 / 副作用：** 只生成日志文本。
**边界：** 不写设置状态。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 闭包
[简单闭包锚点](opttext/closures.md)

## 相关实现
- 调用者：[DeviceSession.reloadSettings()](reloadsettings.md#sym-devicesession-devicesession-reloadsettings-method-sig1)
- 被调者：[DeviceSession.optText.closure@private-func-opttext-t-v-t-string-v-map](opttext/closures.md#sym-devicesession-devicesession-opttext-closure-private-func-opttext-t-v-t-string-v-map-closure-sig1)
