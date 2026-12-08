<a id="sym-cbmiblelink-cbmiblelink-write-method-sig1"></a>
# `CBMibleLink.write(_:_:)`

**签名：** `public func write(_ channel: MibleChannel, _ data: [UInt8]) async throws`<br>
**源码：** [CBMibleLink.swift:438–501](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L438-L501)

**职责：** 按 characteristic properties 选择带响应/无响应；按 maximumWriteValueLength 分块，带响应每块等4s，无响应每块 sleep 20ms；代次失效时取消或抛错。
**状态 / 副作用：** 写入/清理字段：peripheral, chars, connected, connectionGeneration, writeDone, writeErrors, pendingWriteGeneration, pendingWriteCharacteristic；CoreBluetooth调用：cancelPeripheralConnection, maximumWriteValueLength, writeValue。
**边界：** 源码分支：guard let (p, ch, generation) = linkTarget(channel) else {；if characteristic(channel) == nil { throw CBLinkError.characteristicMissing(name(of: channel)) }；while offset < data.count {。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["按 characteristic properties 选择带响应/无响应"]
    N1["按 maximumWriteValueLength 分块，带响应每块等4s，无响应每块 sleep 20ms"]
    N2["代次失效时取消或抛错"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [let-started-lock-withlock](write/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-let-started-lock-withlock-closure-sig1)
- [try-await-waituntil-4-generation-generation](write/closures/try-await-waituntil-4-generation-generation.md#sym-cbmiblelink-cbmiblelink-write-closure-try-await-waituntil-4-generation-generation-closure-sig1)
- [lock-withlock](write/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-lock-withlock-closure-sig1)
- [let-shoulddisconnect-lock-withlock](write/closures/let-shoulddisconnect-lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-let-shoulddisconnect-lock-withlock-closure-sig1)
- [let-errs-lock-withlock](write/closures/let-errs-lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-let-errs-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink.characteristic(_:)](characteristic.md#sym-cbmiblelink-cbmiblelink-characteristic-method-sig1)
- 被调者：[CBMibleLink.isCurrent(_:peripheral:)](iscurrent-peripheral.md#sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1)
- 被调者：[CBMibleLink.linkTarget(_:)](linktarget.md#sym-cbmiblelink-cbmiblelink-linktarget-method-sig1)
- 被调者：[CBMibleLink.name(of:)](name-of.md#sym-cbmiblelink-cbmiblelink-name-of-method-sig1)
- 被调者：[CBMibleLink.readWriteDone()](readwritedone.md#sym-cbmiblelink-cbmiblelink-readwritedone-method-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)
- 被调者：[CBMibleLink.write(_:_:).closure@let-errs-lock-withlock](write/closures/let-errs-lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-let-errs-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.write(_:_:).closure@let-shoulddisconnect-lock-withlock](write/closures/let-shoulddisconnect-lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-let-shoulddisconnect-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.write(_:_:).closure@let-started-lock-withlock](write/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-let-started-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.write(_:_:).closure@lock-withlock](write/closures/lock-withlock.md#sym-cbmiblelink-cbmiblelink-write-closure-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.write(_:_:).closure@try-await-waituntil-4-generation-generation](write/closures/try-await-waituntil-4-generation-generation.md#sym-cbmiblelink-cbmiblelink-write-closure-try-await-waituntil-4-generation-generation-closure-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.characteristic(_:)"]
    THIS --> N0
    N1["CBMibleLink.isCurrent(_:peripheral:)"]
    THIS --> N1
    N2["CBMibleLink.linkTarget(_:)"]
    THIS --> N2
    N3["CBMibleLink.name(of:)"]
    THIS --> N3
    N4["CBMibleLink.readWriteDone()"]
    THIS --> N4
    N5["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N5
    THIS["CBMibleLink.write(_:_:)"]
```
