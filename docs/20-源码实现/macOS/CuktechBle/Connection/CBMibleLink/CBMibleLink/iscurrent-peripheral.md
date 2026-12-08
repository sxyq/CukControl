<a id="sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1"></a>
# `CBMibleLink.isCurrent(_:peripheral:)`

**签名：** `private func isCurrent(_ generation: UInt64, peripheral: CBPeripheral? = nil) -> Bool`<br>
**源码：** [CBMibleLink.swift:506–509](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L506-L509)

**职责：** 锁内比较 generation，并可选比较 peripheral 对象身份。
**结果：** 不抛Swift错误；返回Bool。
**状态 / 副作用：** 写入/清理字段：peripheral, connectionGeneration。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
- 调用者：[CBMibleLink.readFirmware(timeout:)](readfirmware-timeout.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-method-sig1)
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.unsubscribe(_:)](unsubscribe.md#sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1)
- 调用者：[CBMibleLink.write(_:_:)](write.md#sym-cbmiblelink-cbmiblelink-write-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.finishConnect(_:generation:)"]
    N0 --> THIS
    N1["CBMibleLink.readFirmware(timeout:)"]
    N1 --> THIS
    N2["CBMibleLink.subscribe(_:)"]
    N2 --> THIS
    N3["CBMibleLink.unsubscribe(_:)"]
    N3 --> THIS
    N4["CBMibleLink.write(_:_:)"]
    N4 --> THIS
    THIS["CBMibleLink.isCurrent(_:peripheral:)"]
```
