<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-channel-of-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.channel(of:)`

**签名：** `private func channel(of characteristic: CBCharacteristic) -> MibleChannel?`<br>
**源码：** [CBMibleLink.swift:798–802](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L798-L802)

**职责：** 锁内按 CBCharacteristic 对象身份在 chars 中查 MibleChannel。
**结果：** 不抛Swift错误；返回MibleChannel?。
**状态 / 副作用：** 只读字段：lock, chars。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificationStateFor:error:)](peripheral-didupdatenotificationstatefor-error.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatenotificationstatefor-error-method-sig1)
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)](peripheral-didupdatevaluefor-error.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificat..."]
    N0 --> THIS
    N1["CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:..."]
    N1 --> THIS
    THIS["CBMibleLink: CBPeripheralDelegate.channel(of:)"]
```
