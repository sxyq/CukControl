<a id="sym-devicesession-devicesession-handlelinklog-method-sig1"></a>
# `DeviceSession.handleLinkLog(_:_:)`

**签名：** `private func handleLinkLog(_ source: CBMibleLink?, _ msg: String)`<br>
**源码：** [DeviceSession.swift:202–205](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L202-L205)

**职责：** 过滤旧link日志并转交上层。

**流程：** source非nil且等于当前link时调用log。
**状态 / 副作用：** 可能触发onLog。
**边界：** 旧link日志忽略。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 调用者：[DeviceSession.linkOrCreate()](linkorcreate.md#sym-devicesession-devicesession-linkorcreate-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.linkOrCreate()"]
    N0 --> THIS
    N1["DeviceSession.log(_:)"]
    THIS --> N1
    THIS["DeviceSession.handleLinkLog(_:_:)"]
```
