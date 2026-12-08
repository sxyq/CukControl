<a id="sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-method-sig1"></a>
# `CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)`

**签名：** `private func cancelNotify(_ channel: MibleChannel, generation: UInt64, peripheral: CBPeripheral, characteristic: CBCharacteristic)`<br>
**源码：** [CBMibleLink.swift:528–540](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L528-L540)

**职责：** 仅在generation、peripheral、characteristic仍匹配时清pendingNotify/notifyState/activeNotify；此前活跃或等待时请求关闭通知。
**状态 / 副作用：** 写入/清理字段：peripheral, chars, connectionGeneration, notifyState, activeNotify, pendingNotify；CoreBluetooth调用：setNotifyValue。
**边界：** 源码分支：guard connectionGeneration == generation, self.peripheral === peripheral,；if wasActive { peripheral.setNotifyValue(false, for: characteristic) }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [lock-withlock](cancelnotify-generation-peripheral-characteristic/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-closure-lock-withlock-closure-sig1)

## 相关实现
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.unsubscribe(_:)](unsubscribe.md#sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1)
- 被调者：[CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:).closure@lock-withlock](cancelnotify-generation-peripheral-characteristic/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-closure-lock-withlock-closure-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.subscribe(_:)"]
    N0 --> THIS
    N1["CBMibleLink.unsubscribe(_:)"]
    N1 --> THIS
    THIS["CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)"]
```
