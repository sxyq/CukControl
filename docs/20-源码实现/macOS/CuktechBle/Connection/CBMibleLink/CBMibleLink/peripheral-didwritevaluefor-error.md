<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didwritevaluefor-error-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.peripheral(_:didWriteValueFor:error:)`

**签名：** `public func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?)`<br>
**源码：** [CBMibleLink.swift:782–791](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L782-L791)

**职责：** 仅接受当前外设/代次/特征写回调；计数并保存错误摘要。
**状态 / 副作用：** 写入/清理字段：peripheral, writeDone, writeErrors, pendingWriteGeneration, pendingWriteCharacteristic。
**边界：** 源码分支：guard self.peripheral === peripheral,；if let e = error { writeErrors.append(Self.errorSummary(e)) }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 被调者：[CBMibleLink: CBPeripheralDelegate.errorSummary(_:)](errorsummary.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-errorsummary-method-sig1)
