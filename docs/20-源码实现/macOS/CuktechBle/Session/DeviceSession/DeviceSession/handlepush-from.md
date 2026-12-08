<a id="sym-devicesession-devicesession-handlepush-from-method-sig1"></a>
# `DeviceSession.handlePush(_:from:)`

**签名：** `private func handlePush(_ message: MiotMessage, from session: MibleSession)`<br>
**源码：** [DeviceSession.swift:207–225](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L207-L225)

**职责：** 处理端口push快照，或触发PIID16开关回读。
**状态 / 副作用：** 更新snapshot并可能创建异步任务。
**边界：** 错误码、范围、数据格式或会话身份不符时忽略。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["过滤旧session/非push/SIID非2"]
    N1["PIID16空值且无urgent控制时建回读Task"]
    N2["否则仅处理PIID1..4、成功码及可解析PortData，更新端口/时间并通知"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [task](handlepush-from/closures/task.md#sym-devicesession-devicesession-handlepush-from-closure-task-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 被调者：[DeviceSession.handlePush(_:from:).closure@task](handlepush-from/closures/task.md#sym-devicesession-devicesession-handlepush-from-closure-task-closure-sig1)
- 被调者：[DeviceSession.refreshPortSwitch(from:)](refreshportswitch-from.md#sym-devicesession-devicesession-refreshportswitch-from-method-sig1)
- 被调者：[PortData.parse(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/parse.md#sym-miotcodec-portdata-parse-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.connectOnce()"]
    N0 --> THIS
    N1["DeviceSession.refreshPortSwitch(from:)"]
    THIS --> N1
    N2["PortData.parse(_:)"]
    THIS --> N2
    THIS["DeviceSession.handlePush(_:from:)"]
```
