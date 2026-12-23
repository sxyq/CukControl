<a id="sym-devicesession-devicesession-log-method-sig1"></a>
# `DeviceSession.log(_:)`

**签名：** `private func log(_ s: String)`<br>
**源码：** [DeviceSession.swift:898](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L898)

**职责：** 把文本传给onLog。

**流程：** 调用onLog?(s)。
**状态 / 副作用：** 触发上层日志handler。
**边界：** handler为nil时无动作。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

## 相关实现
- 调用者：[DeviceSession.connectOnce()](connectonce.md#sym-devicesession-devicesession-connectonce-method-sig1)
- 调用者：[DeviceSession.handleDisconnect(_:_:)](handledisconnect.md#sym-devicesession-devicesession-handledisconnect-method-sig1)
- 调用者：[DeviceSession.handleLinkLog(_:_:)](handlelinklog.md#sym-devicesession-devicesession-handlelinklog-method-sig1)
- 调用者：[DeviceSession.refreshPortSwitch(from:)](refreshportswitch-from.md#sym-devicesession-devicesession-refreshportswitch-from-method-sig1)
- 调用者：[DeviceSession.reloadSettings()](reloadsettings.md#sym-devicesession-devicesession-reloadsettings-method-sig1)
- 调用者：[DeviceSession.rememberPeripheral(_:from:)](rememberperipheral-from.md#sym-devicesession-devicesession-rememberperipheral-from-method-sig1)
- 调用者：[DeviceSession.runCapture(session:port:onUpdate:onFinish:)](runcapture-session-port-onupdate-onfinish.md#sym-devicesession-devicesession-runcapture-session-port-onupdate-onfinish-method-sig1)
- 调用者：[DeviceSession.setProtocol(_:port:on:)](setprotocol-port-on.md#sym-devicesession-devicesession-setprotocol-port-on-method-sig1)
- 调用者：[DeviceSession.start()](start.md#sym-devicesession-devicesession-start-method-sig1)
- 调用者：[DeviceSession.startCapture(port:onUpdate:onFinish:)](startcapture-port-onupdate-onfinish.md#sym-devicesession-devicesession-startcapture-port-onupdate-onfinish-method-sig1)
- 调用者：[DeviceSession.stopCapture()](stopcapture.md#sym-devicesession-devicesession-stopcapture-method-sig1)
- 调用者：[DeviceSession.writeSetting(piid:value:name:strict:)](writesetting-piid-value-name-strict.md#sym-devicesession-devicesession-writesetting-piid-value-name-strict-method-sig1)

```mermaid
flowchart LR
    N0["DeviceSession.connectOnce()"]
    N0 --> THIS
    N1["DeviceSession.handleDisconnect(_:_:)"]
    N1 --> THIS
    N2["DeviceSession.handleLinkLog(_:_:)"]
    N2 --> THIS
    N3["DeviceSession.refreshPortSwitch(from:)"]
    N3 --> THIS
    N4["DeviceSession.reloadSettings()"]
    N4 --> THIS
    N5["DeviceSession.rememberPeripheral(_:from:)"]
    N5 --> THIS
    N6["DeviceSession.runCapture(session:port:onUpdate:onFinish:)"]
    N6 --> THIS
    N7["DeviceSession.setProtocol(_:port:on:)"]
    N7 --> THIS
    N8["DeviceSession.start()"]
    N8 --> THIS
    N9["DeviceSession.startCapture(port:onUpdate:onFinish:)"]
    N9 --> THIS
    N10["DeviceSession.stopCapture()"]
    N10 --> THIS
    N11["DeviceSession.writeSetting(piid:value:name:strict:)"]
    N11 --> THIS
    THIS["DeviceSession.log(_:)"]
```
