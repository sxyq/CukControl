<a id="sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1"></a>
# `CBMibleLink.finishConnect(_:generation:)`

**签名：** `private func finishConnect(_ p: CBPeripheral, generation: UInt64) async throws`<br>
**源码：** [CBMibleLink.swift:209–264](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L209-L264)

**职责：** generation 与 peripheral 身份确认后设置 delegate；未连接时等 15s；发现 FE95 service 等 10s、发现 characteristics 再等 10s；缺服务抛 characteristicMissing；记录特征并更新 preferred identifier。
**状态 / 副作用：** 写入/清理字段：peripheral, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration；CoreBluetooth调用：connect, discoverCharacteristics, discoverServices；回调：onPeripheralIdentified。
**边界：** 源码分支：guard connectionGeneration == generation else { throw CancellationError() }；if !already { central.connect(p, options: nil) }；if !already {。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["generation 与 peripheral 身份确认后设置 delegate"]
    N1["未连接时等 15s"]
    N2["发现 FE95 service 等 10s、发现 characteristics 再等 10s"]
    N3["缺服务抛 characteristicMissing"]
    N4["记录特征并更新 preferred identifier"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](finishconnect-generation/closures.md)
- [let-already-try-lock-withlock](finishconnect-generation/closures/let-already-try-lock-withlock.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-let-already-try-lock-withlock-closure-sig1)
- [try-await-waituntil-15-generation-generation](finishconnect-generation/closures/try-await-waituntil-15-generation-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-15-generation-generation-closure-sig1)
- [try-await-waituntil-10-generation-generation](finishconnect-generation/closures/try-await-waituntil-10-generation-generation-1.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-10-generation-generation-closure-sig1)
- [lock-withlock](finishconnect-generation/closures/lock-withlock-2.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-lock-withlock-closure-sig2)
- [try-await-waituntil-10-generation-generation](finishconnect-generation/closures/try-await-waituntil-10-generation-generation-2.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-10-generation-generation-closure-sig2)

## 相关实现
- 调用者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 被调者：[CBMibleLink.finishConnect(_:generation:).closure@let-already-try-lock-withlock](finishconnect-generation/closures/let-already-try-lock-withlock.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-let-already-try-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.finishConnect(_:generation:).closure@lock-withlock](finishconnect-generation/closures.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.finishConnect(_:generation:).closure@lock-withlock](finishconnect-generation/closures/lock-withlock-2.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-lock-withlock-closure-sig2)
- 被调者：[CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation](finishconnect-generation/closures/try-await-waituntil-10-generation-generation-1.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-10-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-10-generation-generation](finishconnect-generation/closures/try-await-waituntil-10-generation-generation-2.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-10-generation-generation-closure-sig2)
- 被调者：[CBMibleLink.finishConnect(_:generation:).closure@try-await-waituntil-15-generation-generation](finishconnect-generation/closures/try-await-waituntil-15-generation-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-closure-try-await-waituntil-15-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.isCurrent(_:peripheral:)](iscurrent-peripheral.md#sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1)
- 被调者：[CBMibleLink.log(_:)](log.md#sym-cbmiblelink-cbmiblelink-log-method-sig1)
- 被调者：[CBMibleLink.readCharNames()](readcharnames.md#sym-cbmiblelink-cbmiblelink-readcharnames-method-sig1)
- 被调者：[CBMibleLink.readCharsDiscovered()](readcharsdiscovered.md#sym-cbmiblelink-cbmiblelink-readcharsdiscovered-method-sig1)
- 被调者：[CBMibleLink.readConnectFailure()](readconnectfailure.md#sym-cbmiblelink-cbmiblelink-readconnectfailure-method-sig1)
- 被调者：[CBMibleLink.readConnected()](readconnected.md#sym-cbmiblelink-cbmiblelink-readconnected-method-sig1)
- 被调者：[CBMibleLink.readService()](readservice.md#sym-cbmiblelink-cbmiblelink-readservice-method-sig1)
- 被调者：[CBMibleLink.readServicesDiscovered()](readservicesdiscovered.md#sym-cbmiblelink-cbmiblelink-readservicesdiscovered-method-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.connect(mac:scanTimeout:)"]
    N0 --> THIS
    N1["CBMibleLink.connect(mac:scanTimeout:)"]
    THIS --> N1
    N2["CBMibleLink.isCurrent(_:peripheral:)"]
    THIS --> N2
    N3["CBMibleLink.log(_:)"]
    THIS --> N3
    N4["CBMibleLink.readCharNames()"]
    THIS --> N4
    N5["CBMibleLink.readCharsDiscovered()"]
    THIS --> N5
    N6["CBMibleLink.readConnectFailure()"]
    THIS --> N6
    N7["CBMibleLink.readConnected()"]
    THIS --> N7
    N8["CBMibleLink.readService()"]
    THIS --> N8
    N9["CBMibleLink.readServicesDiscovered()"]
    THIS --> N9
    N10["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N10
    THIS["CBMibleLink.finishConnect(_:generation:)"]
```
