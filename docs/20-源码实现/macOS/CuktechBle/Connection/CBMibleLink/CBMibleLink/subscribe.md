<a id="sym-cbmiblelink-cbmiblelink-subscribe-method-sig1"></a>
# `CBMibleLink.subscribe(_:)`

**签名：** `public func subscribe(_ channel: MibleChannel) async throws`<br>
**源码：** [CBMibleLink.swift:387–413](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L387-L413)

**职责：** 确认 characteristic/连接；若支持 notify/indicate，设置 pending 并 setNotifyValue(true)，等 5s；错误或未生效抛错。
**状态 / 副作用：** 写入/清理字段：peripheral, chars, connectionGeneration, notifyState, notifyErrors, pendingNotify；CoreBluetooth调用：setNotifyValue。
**边界：** 源码分支：guard let (p, ch, generation) = linkTarget(channel) else {；if characteristic(channel) == nil { throw CBLinkError.characteristicMissing(name(of: channel)) }；if ch.properties.contains(.notify) || ch.properties.contains(.indicate) {。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["确认 characteristic/连接"]
    N1["若支持 notify/indicate，设置 pending 并 setNotifyValue(true)，等 5s"]
    N2["错误或未生效抛错"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [let-started-lock-withlock](subscribe/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-subscribe-closure-let-started-lock-withlock-closure-sig1)
- [try-await-waituntil-5-generation-generation](subscribe/closures/try-await-waituntil-5-generation-generation.md#sym-cbmiblelink-cbmiblelink-subscribe-closure-try-await-waituntil-5-generation-generation-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)](cancelnotify-generation-peripheral-characteristic.md#sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-method-sig1)
- 被调者：[CBMibleLink.characteristic(_:)](characteristic.md#sym-cbmiblelink-cbmiblelink-characteristic-method-sig1)
- 被调者：[CBMibleLink.isCurrent(_:peripheral:)](iscurrent-peripheral.md#sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1)
- 被调者：[CBMibleLink.linkTarget(_:)](linktarget.md#sym-cbmiblelink-cbmiblelink-linktarget-method-sig1)
- 被调者：[CBMibleLink.name(of:)](name-of.md#sym-cbmiblelink-cbmiblelink-name-of-method-sig1)
- 被调者：[CBMibleLink.readNotify(_:)](readnotify.md#sym-cbmiblelink-cbmiblelink-readnotify-method-sig1)
- 被调者：[CBMibleLink.readNotifyError(_:)](readnotifyerror.md#sym-cbmiblelink-cbmiblelink-readnotifyerror-method-sig1)
- 被调者：[CBMibleLink.readNotifyPending(_:)](readnotifypending.md#sym-cbmiblelink-cbmiblelink-readnotifypending-method-sig1)
- 被调者：[CBMibleLink.subscribe(_:).closure@let-started-lock-withlock](subscribe/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-subscribe-closure-let-started-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.subscribe(_:).closure@try-await-waituntil-5-generation-generation](subscribe/closures/try-await-waituntil-5-generation-generation.md#sym-cbmiblelink-cbmiblelink-subscribe-closure-try-await-waituntil-5-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)"]
    THIS --> N0
    N1["CBMibleLink.characteristic(_:)"]
    THIS --> N1
    N2["CBMibleLink.isCurrent(_:peripheral:)"]
    THIS --> N2
    N3["CBMibleLink.linkTarget(_:)"]
    THIS --> N3
    N4["CBMibleLink.name(of:)"]
    THIS --> N4
    N5["CBMibleLink.readNotify(_:)"]
    THIS --> N5
    N6["CBMibleLink.readNotifyError(_:)"]
    THIS --> N6
    N7["CBMibleLink.readNotifyPending(_:)"]
    THIS --> N7
    N8["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N8
    THIS["CBMibleLink.subscribe(_:)"]
```
