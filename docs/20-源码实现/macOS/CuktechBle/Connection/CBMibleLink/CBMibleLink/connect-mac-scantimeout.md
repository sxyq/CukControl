<a id="sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1"></a>
# `CBMibleLink.connect(mac:scanTimeout:)`

**签名：** `public func connect(mac: [UInt8], scanTimeout: TimeInterval = 20) async throws`<br>
**源码：** [CBMibleLink.swift:141–205](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L141-L205)

**职责：** 校验 MAC 六字节；清旧连接并增加 generation；等蓝牙状态 30s；优先接管已知 identifier；否则扫描 FE95 并匹配广播 MAC；命中后 stopScan 并完成 connect/service/characteristic 发现。超时后再试已连接外设。
**状态 / 副作用：** 写入/清理字段：chars, found, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyErrors, activeNotify, targetMAC；CoreBluetooth调用：scanForPeripherals, stopScan。
**边界：** 源码分支：guard mac.count == 6 else { throw CBLinkError.deviceNotFound("MAC 格式不对") }；guard state == .poweredOn else {；if let p = adoptableConnected() {。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["校验 MAC 六字节"]
    N1["清旧连接并增加 generation"]
    N2["等蓝牙状态 30s"]
    N3["优先接管已知 identifier"]
    N4["否则扫描 FE95 并匹配广播 MAC"]
    N5["命中后 stopScan 并完成 connect/service/characteristic 发现"]
    N6["超时后再试已连接外设"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
[简单闭包锚点](connect-mac-scantimeout/closures.md)
- [let-generation-lock-withlock](connect-mac-scantimeout/closures/let-generation-lock-withlock.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-let-generation-lock-withlock-closure-sig1)
- [try-await-waituntil-30-generation-generation](connect-mac-scantimeout/closures/try-await-waituntil-30-generation-generation.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-try-await-waituntil-30-generation-generation-closure-sig1)
- [try-await-waituntil-scantimeout-generation-generation](connect-mac-scantimeout/closures/try-await-waituntil-scantimeout-generation-gener.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-try-await-waituntil-scantimeout-generation-generation-closure-sig1)

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
- 被调者：[CBMibleLink.adoptableConnected()](adoptableconnected.md#sym-cbmiblelink-cbmiblelink-adoptableconnected-method-sig1)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@let-generation-lock-withlock](connect-mac-scantimeout/closures/let-generation-lock-withlock.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-let-generation-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock](connect-mac-scantimeout/closures.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock](connect-mac-scantimeout/closures.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig2)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock](connect-mac-scantimeout/closures.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig3)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@lock-withlock](connect-mac-scantimeout/closures.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-lock-withlock-closure-sig4)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-30-generation-generation](connect-mac-scantimeout/closures/try-await-waituntil-30-generation-generation.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-try-await-waituntil-30-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.connect(mac:scanTimeout:).closure@try-await-waituntil-scantimeout-generation-generation](connect-mac-scantimeout/closures/try-await-waituntil-scantimeout-generation-gener.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-closure-try-await-waituntil-scantimeout-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.dropStaleConnection()](dropstaleconnection.md#sym-cbmiblelink-cbmiblelink-dropstaleconnection-method-sig1)
- 被调者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
- 被调者：[CBMibleLink.log(_:)](log.md#sym-cbmiblelink-cbmiblelink-log-method-sig1)
- 被调者：[CBMibleLink.readFound()](readfound.md#sym-cbmiblelink-cbmiblelink-readfound-method-sig1)
- 被调者：[CBMibleLink.readState()](readstate.md#sym-cbmiblelink-cbmiblelink-readstate-method-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.finishConnect(_:generation:)"]
    N0 --> THIS
    N1["CBMibleLink.adoptableConnected()"]
    THIS --> N1
    N2["CBMibleLink.dropStaleConnection()"]
    THIS --> N2
    N3["CBMibleLink.finishConnect(_:generation:)"]
    THIS --> N3
    N4["CBMibleLink.log(_:)"]
    THIS --> N4
    N5["CBMibleLink.readFound()"]
    THIS --> N5
    N6["CBMibleLink.readState()"]
    THIS --> N6
    N7["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N7
    THIS["CBMibleLink.connect(mac:scanTimeout:)"]
```

**需求：** [R-03](../../../../../../10-需求/产品需求索引.md)
