<a id="sym-devicesession-devicesession-teardownlink-method-sig1"></a>
# `DeviceSession.teardownLink()`

**签名：** `private func teardownLink()`<br>
**源码：** [DeviceSession.swift:116–125](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L116-L125)

**职责：** 停止并丢弃CBMibleLink及MibleSession。
**状态 / 副作用：** 解除handler并取消外设连接/扫描。
**边界：** 整体停止路径使用；重连用dropConnection。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["暂存旧link"]
    N1["link/mible设nil"]
    N2["清旧link的四个handler"]
    N3["调用shutdown"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[DeviceSession.stop()](stop.md#sym-devicesession-devicesession-stop-method-sig1)
