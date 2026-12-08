<a id="sym-cbmiblelink-cbmiblelink-dropstaleconnection-method-sig1"></a>
# `CBMibleLink.dropStaleConnection()`

**签名：** `private func dropStaleConnection() async`<br>
**源码：** [CBMibleLink.swift:269–303](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L269-L303)

**职责：** generation 加一并清空旧外设/GATT/通知/写状态；若旧外设仍连接则 cancel 并等最多 3s，超时记日志后继续。
**状态 / 副作用：** 写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；CoreBluetooth调用：cancelPeripheralConnection。
**边界：** 源码分支：guard let old = old, old.state != .disconnected else { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [let-old-lock-withlock](dropstaleconnection/closures/let-old-lock-withlock.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-closure-let-old-lock-withlock-closure-sig1)
- [try-await-waituntil-3](dropstaleconnection/closures/try-await-waituntil-3.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-closure-try-await-waituntil-3-closure-sig1)

## 相关实现
- 调用者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 被调者：[CBMibleLink.dropStaleConnection().closure@let-old-lock-withlock](dropstaleconnection/closures/let-old-lock-withlock.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-closure-let-old-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.dropStaleConnection().closure@try-await-waituntil-3](dropstaleconnection/closures/try-await-waituntil-3.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-closure-try-await-waituntil-3-closure-sig1)
- 被调者：[CBMibleLink.log(_:)](log.md#sym-cbmiblelink-cbmiblelink-log-method-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.connect(mac:scanTimeout:)"]
    N0 --> THIS
    N1["CBMibleLink.log(_:)"]
    THIS --> N1
    N2["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N2
    THIS["CBMibleLink.dropStaleConnection()"]
```
