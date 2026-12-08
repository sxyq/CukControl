<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:)`

**签名：** `public func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?)`<br>
**源码：** [CBMibleLink.swift:759–780](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L759-L780)

**职责：** 忽略错误/无值；先确认当前连接；固件 characteristic 写 firmwareValue/done；其他值只在 activeNotify 代次与对象匹配时转发。
**状态 / 副作用：** 写入/清理字段：peripheral, connectionGeneration, firmwareValue, firmwareDone；回调：onNotification。
**边界：** 源码分支：guard error == nil, let data = characteristic.value else { return }；guard self.peripheral === peripheral, connected else { return nil }；guard let (generation, fw, fwGeneration) = values else { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["忽略错误/无值"]
    N1["先确认当前连接"]
    N2["固件 characteristic 写 firmwareValue/done"]
    N3["其他值只在 activeNotify 代次与对象匹配时转发"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](peripheral-didupdatevaluefor-error/closures.md)
- [let-values-lock-withlock](peripheral-didupdatevaluefor-error/closures/let-values-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-let-values-lock-withlock-closure-sig1)
- [lock-withlock](peripheral-didupdatevaluefor-error/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBPeripheralDelegate.channel(of:)](channel-of.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-channel-of-method-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@let-active-lock-withlock](peripheral-didupdatevaluefor-error/closures.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-let-active-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@let-values-lock-withlock](peripheral-didupdatevaluefor-error/closures/let-values-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-let-values-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateValueFor:error:).closure@lock-withlock](peripheral-didupdatevaluefor-error/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatevaluefor-error-closure-lock-withlock-closure-sig1)
