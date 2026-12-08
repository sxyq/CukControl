<a id="sym-devicesession-devicesession-stopcapture-method-sig1"></a>
# `DeviceSession.stopCapture()`

**签名：** `public func stopCapture()`<br>
**源码：** [DeviceSession.swift:605–609](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L605-L609)

**职责：** 请求取消当前采集。

**流程：** 无任务直接返回；否则记录日志并cancel。
**状态 / 副作用：** 取消标记由runCapture收尾清字段。
**边界：** 不等待任务完成；stop()会await。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)
