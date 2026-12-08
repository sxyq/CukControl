<a id="sym-cbmiblelink-cbmiblelink-disconnect-method-sig1"></a>
# `CBMibleLink.disconnect()`

**签名：** `public func disconnect()`<br>
**源码：** [CBMibleLink.swift:319–342](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L319-L342)

**职责：** generation 加一，清本地 peripheral/GATT/操作状态，再异步请求系统取消外设连接。
**状态 / 副作用：** 写入/清理字段：peripheral, service, chars, connected, connectionGeneration, pendingConnectGeneration, connectFailure, pendingServicesGeneration, pendingCharacteristicsGeneration, notifyState, notifyErrors, activeNotify, pendingWriteGeneration, pendingWriteCharacteristic, pendingNotify, firmwareChar, firmwareGeneration；CoreBluetooth调用：cancelPeripheralConnection。
**边界：** 源码分支：if let p = p { central.cancelPeripheralConnection(p) }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
- [let-p-lock-withlock](disconnect/closures/let-p-lock-withlock.md#sym-cbmiblelink-cbmiblelink-disconnect-closure-let-p-lock-withlock-closure-sig1)

## 相关实现
- 调用者：[CBMibleLink.shutdown()](shutdown.md#sym-cbmiblelink-cbmiblelink-shutdown-method-sig1)
- 被调者：[CBMibleLink.disconnect().closure@let-p-lock-withlock](disconnect/closures/let-p-lock-withlock.md#sym-cbmiblelink-cbmiblelink-disconnect-closure-let-p-lock-withlock-closure-sig1)
