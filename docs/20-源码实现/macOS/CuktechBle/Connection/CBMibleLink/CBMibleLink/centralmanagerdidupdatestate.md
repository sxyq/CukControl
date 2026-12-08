<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanagerdidupdatestate-method-sig1"></a>
# `CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)`

**签名：** `public func centralManagerDidUpdateState(_ central: CBCentralManager)`<br>
**源码：** [CBMibleLink.swift:576–605](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L576-L605)

**职责：** 记录central状态；poweredOn丢失时递增代次并清理连接/GATT/通知/写入/固件待处理状态；已连接时调用断连回调。
**状态 / 副作用：** 写入/清理字段：service, chars, centralState, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；回调：onDisconnect。
**边界：** 源码分支：if lostBluetooth {；if disconnected { onDisconnect?("蓝牙状态已改变") }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["记录central状态"]
    N1["poweredOn丢失时递增代次并清理连接/GATT/通知/写入/固件待处理状态"]
    N2["已连接时调用断连回调"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [let-disconnected-lock-withlock](centralmanagerdidupdatestate/closures/let-disconnected-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanagerdidupdatestate-closure-let-disconnected-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBCentralManagerDelegate.centralManagerDidUpdateState(_:).closure@let-disconnected-lock-withlock](centralmanagerdidupdatestate/closures/let-disconnected-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanagerdidupdatestate-closure-let-disconnected-lock-withlock-closure-sig1)
