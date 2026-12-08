<a id="sym-cbmiblelink-cbmiblelink-readstate-method-sig1"></a>
# `CBMibleLink.readState()`

**签名：** `private func readState() -> CBManagerState`<br>
**源码：** [CBMibleLink.swift:505–505](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L505-L505)

**职责：** 在NSLock内读取centralState并释放锁。
**结果：** CBManagerState；不抛错。
**状态 / 副作用：** 只读字段：lock, centralState。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 调用者：[CBMibleLink.shutdown()](shutdown.md#sym-cbmiblelink-cbmiblelink-shutdown-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.connect(mac:scanTimeout:)"]
    N0 --> THIS
    N1["CBMibleLink.shutdown()"]
    N1 --> THIS
    THIS["CBMibleLink.readState()"]
```
