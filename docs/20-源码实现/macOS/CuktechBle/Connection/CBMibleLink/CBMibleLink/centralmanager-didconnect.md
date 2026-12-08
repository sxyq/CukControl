<a id="sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didconnect-method-sig1"></a>
# `CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:)`

**签名：** `public func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral)`<br>
**源码：** [CBMibleLink.swift:632–643](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L632-L643)

**职责：** 仅接受当前 peripheral 且 generation pending 的成功连接，清 pending 并置 connected。
**状态 / 副作用：** 写入/清理字段：peripheral, connected, pendingConnectGeneration, connectFailure。
**边界：** 源码分支：guard self.peripheral === peripheral, peripheral.state == .connected,；guard accepted else { return }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [let-accepted-lock-withlock](centralmanager-didconnect/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didconnect-closure-let-accepted-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBCentralManagerDelegate.centralManager(_:didConnect:).closure@let-accepted-lock-withlock](centralmanager-didconnect/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbcentralmanagerdelegate-centralmanager-didconnect-closure-let-accepted-lock-withlock-closure-sig1)
