<a id="sym-cbmiblelink-cbmiblelink-shutdown-method-sig1"></a>
# `CBMibleLink.shutdown()`

**签名：** `public func shutdown()`<br>
**源码：** [CBMibleLink.swift:314–317](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L314-L317)

**职责：** poweredOn 时 stopScan，继而调用 disconnect；不等待系统断连完成。
**状态 / 副作用：** 只读字段：central；CoreBluetooth调用：stopScan。
**边界：** 源码分支：if readState() == .poweredOn { central.stopScan() }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 被调者：[CBMibleLink.disconnect()](disconnect.md#sym-cbmiblelink-cbmiblelink-disconnect-method-sig1)
- 被调者：[CBMibleLink.readState()](readstate.md#sym-cbmiblelink-cbmiblelink-readstate-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.disconnect()"]
    THIS --> N0
    N1["CBMibleLink.readState()"]
    THIS --> N1
    THIS["CBMibleLink.shutdown()"]
```
