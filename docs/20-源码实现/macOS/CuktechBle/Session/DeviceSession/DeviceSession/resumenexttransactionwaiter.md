<a id="sym-devicesession-devicesession-resumenexttransactionwaiter-method-sig1"></a>
# `DeviceSession.resumeNextTransactionWaiter()`

**签名：** `private func resumeNextTransactionWaiter()`<br>
**源码：** [DeviceSession.swift:766–776](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L766-L776)

**职责：** 优先恢复urgent FIFO队首，否则恢复后台队首。
**状态 / 副作用：** 更新busy并恢复一个continuation。
**边界：** urgent优先；队内FIFO。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["urgent非空则置busy并移首恢复"]
    N1["否则background同样处理"]
    N2["都空则busy=false"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
