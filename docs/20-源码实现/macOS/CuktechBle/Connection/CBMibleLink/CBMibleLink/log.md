<a id="sym-cbmiblelink-cbmiblelink-log-method-sig1"></a>
# `CBMibleLink.log(_:)`

**签名：** `private func log(_ s: String)`<br>
**源码：** [CBMibleLink.swift:561–561](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L561-L561)

**职责：** 将文本转发给 onLog。
**状态 / 副作用：** 无共享状态读写；回调：onLog。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 调用者：[CBMibleLink.dropStaleConnection()](dropstaleconnection.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-method-sig1)
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.connect(mac:scanTimeout:)"]
    N0 --> THIS
    N1["CBMibleLink.dropStaleConnection()"]
    N1 --> THIS
    N2["CBMibleLink.finishConnect(_:generation:)"]
    N2 --> THIS
    THIS["CBMibleLink.log(_:)"]
```
