<a id="sym-devicesession-devicesession-stop-method-sig1"></a>
# `DeviceSession.stop()`

**签名：** `public func stop() async`<br>
**源码：** [DeviceSession.swift:97–104](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L97-L104)

**职责：** 停止会话，等待采集任务结束并彻底释放link。
**状态 / 副作用：** 清理协议会话、回调、central及连接。
**边界：** 等待采集任务结束后才拆link。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["设running=false"]
    N1["取消captureTask并await其value"]
    N2["清任务字段"]
    N3["teardownLink"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[DeviceSession.teardownLink()](teardownlink.md#sym-devicesession-devicesession-teardownlink-method-sig1)
