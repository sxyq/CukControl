<a id="sym-cbmiblelink-cbmiblelink-characteristic-method-sig1"></a>
# `CBMibleLink.characteristic(_:)`

**签名：** `private func characteristic(_ ch: MibleChannel) -> CBCharacteristic?`<br>
**源码：** [CBMibleLink.swift:519–521](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L519-L521)

**职责：** 锁内按 MibleChannel 查询 characteristic。
**结果：** 不抛Swift错误；返回CBCharacteristic?。
**状态 / 副作用：** 只读字段：lock, chars。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.write(_:_:)](write.md#sym-cbmiblelink-cbmiblelink-write-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.subscribe(_:)"]
    N0 --> THIS
    N1["CBMibleLink.write(_:_:)"]
    N1 --> THIS
    THIS["CBMibleLink.characteristic(_:)"]
```
