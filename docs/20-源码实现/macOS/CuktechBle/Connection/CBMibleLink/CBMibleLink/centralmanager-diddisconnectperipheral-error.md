<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddisconnectperipheral-error-method-sig1"></a>
# `CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:)`

**签名：** `public func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?)`<br>
**源码：** [CBMibleLink.swift:659–688](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L659-L688)

**职责：** 校验断开状态和当前 peripheral；generation 加一并清 GATT/notify/write/fw，记录原因并回调上层。
**状态 / 副作用：** 写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, servicesDiscovered, pendingServicesGeneration, charsDiscovered, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；回调：onDisconnect。
**边界：** 源码分支：guard peripheral.state == .disconnected else { return }；guard self.peripheral === peripheral, pendingConnectGeneration != connectionGeneration else { return false }；guard accepted else { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [let-accepted-lock-withlock](centralmanager-diddisconnectperipheral-error/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddisconnectperipheral-error-closure-let-accepted-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBCentralManagerDelegate.centralManager(_:didDisconnectPeripheral:error:).closure@let-accepted-lock-withlock](centralmanager-diddisconnectperipheral-error/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-diddisconnectperipheral-error-closure-let-accepted-lock-withlock-closure-sig1)
