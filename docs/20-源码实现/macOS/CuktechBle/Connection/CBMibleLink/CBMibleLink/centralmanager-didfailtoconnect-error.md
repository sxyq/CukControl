<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didfailtoconnect-error-method-sig1"></a>
# `CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:)`

**签名：** `public func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?)`<br>
**源码：** [CBMibleLink.swift:645–657](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L645-L657)

**职责：** 仅接受当前连接代次的失败回调；保存 NSError domain/code 并清 connected。
**状态 / 副作用：** 写入/清理字段：peripheral, connected, pendingConnectGeneration, connectFailure。
**边界：** 源码分支：guard self.peripheral === peripheral, peripheral.state != .connected,；guard accepted else { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [let-accepted-lock-withlock](centralmanager-didfailtoconnect-error/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didfailtoconnect-error-closure-let-accepted-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBCentralManagerDelegate.centralManager(_:didFailToConnect:error:).closure@let-accepted-lock-withlock](centralmanager-didfailtoconnect-error/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didfailtoconnect-error-closure-let-accepted-lock-withlock-closure-sig1)
