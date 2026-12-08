<a id="sym-devicesession-devicesession-rememberperipheral-from-method-sig1"></a>
# `DeviceSession.rememberPeripheral(_:from:)`

**签名：** `private func rememberPeripheral(_ id: UUID, from source: CBMibleLink?)`<br>
**源码：** [DeviceSession.swift:152–158](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L152-L158)

**职责：** 只记录当前link识别到的新UUID并通知上层。

**流程：** 过滤nil、旧link和同UUID；写knownPeripheral、记日志并调用回调。
**状态 / 副作用：** 可能由上层保存配置。
**边界：** 旧link迟到回调不更新。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 调用者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 被调者：[DeviceSession.log(_:)](log.md#sym-devicesession-devicesession-log-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.connectOnce()"]
    N0 --> THIS
    N1["DeviceSession.log(_:)"]
    THIS --> N1
    THIS["DeviceSession.rememberPeripheral(_:from:)"]
```
