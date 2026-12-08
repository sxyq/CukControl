<a id="sym-cbmiblelink-cbmiblelink-linktarget-method-sig1"></a>
# `CBMibleLink.linkTarget(_:)`

**签名：** `private func linkTarget(_ channel: MibleChannel) -> (CBPeripheral, CBCharacteristic, UInt64)?`<br>
**源码：** [CBMibleLink.swift:522–527](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L522-L527)

**职责：** 锁内确认 connected/peripheral/channel characteristic，并返回当前 generation。
**结果：** 不抛Swift错误；返回(CBPeripheral, CBCharacteristic, UInt64)?。
**状态 / 副作用：** 只读字段：lock, peripheral, chars, connected, connectionGeneration。
**边界：** 源码分支：guard connected, let peripheral, let characteristic = chars[channel] else { return nil }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [lock-withlock](linktarget/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-linktarget-closure-lock-withlock-closure-sig1)

## 相关实现
- 调用者：[CBMibleLink.subscribe(_:)](subscribe.md#sym-cbmiblelink-cbmiblelink-subscribe-method-sig1)
- 调用者：[CBMibleLink.unsubscribe(_:)](unsubscribe.md#sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1)
- 调用者：[CBMibleLink.write(_:_:)](write.md#sym-cbmiblelink-cbmiblelink-write-method-sig1)
- 被调者：[CBMibleLink.linkTarget(_:).closure@lock-withlock](linktarget/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-linktarget-closure-lock-withlock-closure-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.subscribe(_:)"]
    N0 --> THIS
    N1["CBMibleLink.unsubscribe(_:)"]
    N1 --> THIS
    N2["CBMibleLink.write(_:_:)"]
    N2 --> THIS
    THIS["CBMibleLink.linkTarget(_:)"]
```
