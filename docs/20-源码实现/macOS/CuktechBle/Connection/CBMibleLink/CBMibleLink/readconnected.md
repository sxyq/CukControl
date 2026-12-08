<a id="sym-cbmiblelink-cbmiblelink-readconnected-method-sig1"></a>
# `CBMibleLink.readConnected()`

**签名：** `private func readConnected() -> Bool`<br>
**源码：** [CBMibleLink.swift:511–511](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L511-L511)

**职责：** 在NSLock内读取connected标志。
**结果：** Bool；不抛错。
**状态 / 副作用：** 只读字段：lock, connected。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
- 调用者：[CBMibleLink.isConnected](isconnected.md#sym-cbmiblelink-cbmiblelink-isconnected-getter-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.finishConnect(_:generation:)"]
    N0 --> THIS
    N1["CBMibleLink.isConnected"]
    N1 --> THIS
    THIS["CBMibleLink.readConnected()"]
```
