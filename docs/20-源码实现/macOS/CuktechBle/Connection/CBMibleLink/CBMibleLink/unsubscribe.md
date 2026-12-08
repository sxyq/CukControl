<a id="sym-cbmiblelink-cbmiblelink-unsubscribe-method-sig1"></a>
# `CBMibleLink.unsubscribe(_:)`

**签名：** `public func unsubscribe(_ channel: MibleChannel) async throws`<br>
**源码：** [CBMibleLink.swift:415–436](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L415-L436)

**职责：** 无当前 target 时返回；否则关闭 notify、等最多 5s并校验回调状态。
**状态 / 副作用：** 写入/清理字段：peripheral, chars, connectionGeneration, notifyState, notifyErrors, activeNotify, pendingNotify；CoreBluetooth调用：setNotifyValue。
**边界：** 源码分支：guard let (p, ch, generation) = linkTarget(channel) else { return }；guard connectionGeneration == generation, peripheral === p, connected, chars[channel] === ch else { return false }；guard started else { throw CancellationError() }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [let-started-lock-withlock](unsubscribe/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-unsubscribe-closure-let-started-lock-withlock-closure-sig1)
- [try-await-waituntil-5-generation-generation](unsubscribe/closures/try-await-waituntil-5-generation-generation.md#sym-cbmiblelink-cbmiblelink-unsubscribe-closure-try-await-waituntil-5-generation-generation-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)](cancelnotify-generation-peripheral-characteristic.md#sym-cbmiblelink-cbmiblelink-cancelnotify-generation-peripheral-characteristic-method-sig1)
- 被调者：[CBMibleLink.isCurrent(_:peripheral:)](iscurrent-peripheral.md#sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1)
- 被调者：[CBMibleLink.linkTarget(_:)](linktarget.md#sym-cbmiblelink-cbmiblelink-linktarget-method-sig1)
- 被调者：[CBMibleLink.readNotify(_:)](readnotify.md#sym-cbmiblelink-cbmiblelink-readnotify-method-sig1)
- 被调者：[CBMibleLink.readNotifyError(_:)](readnotifyerror.md#sym-cbmiblelink-cbmiblelink-readnotifyerror-method-sig1)
- 被调者：[CBMibleLink.readNotifyPending(_:)](readnotifypending.md#sym-cbmiblelink-cbmiblelink-readnotifypending-method-sig1)
- 被调者：[CBMibleLink.unsubscribe(_:).closure@let-started-lock-withlock](unsubscribe/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-unsubscribe-closure-let-started-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.unsubscribe(_:).closure@try-await-waituntil-5-generation-generation](unsubscribe/closures/try-await-waituntil-5-generation-generation.md#sym-cbmiblelink-cbmiblelink-unsubscribe-closure-try-await-waituntil-5-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.cancelNotify(_:generation:peripheral:characteristic:)"]
    THIS --> N0
    N1["CBMibleLink.isCurrent(_:peripheral:)"]
    THIS --> N1
    N2["CBMibleLink.linkTarget(_:)"]
    THIS --> N2
    N3["CBMibleLink.readNotify(_:)"]
    THIS --> N3
    N4["CBMibleLink.readNotifyError(_:)"]
    THIS --> N4
    N5["CBMibleLink.readNotifyPending(_:)"]
    THIS --> N5
    N6["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N6
    THIS["CBMibleLink.unsubscribe(_:)"]
```
