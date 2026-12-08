<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)`

**签名：** `public func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?)`<br>
**源码：** [CBMibleLink.swift:705–732](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L705-L732)

**职责：** 先确认当前 service/代次；将 channel UUID 映射为特征，另取 UUID 0004 固件特征；二次代次校验后提交。
**状态 / 副作用：** 写入/清理字段：peripheral, service, chars, connectionGeneration, charsDiscovered, pendingCharacteristicsGeneration, firmwareChar。
**边界：** 源码分支：guard self.peripheral === peripheral, connected, self.service === service,；guard let generation else { return }；if ch.uuid == CBUUID(string: "0004") { fw = ch }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["先确认当前 service/代次"]
    N1["将 channel UUID 映射为特征，另取 UUID 0004 固件特征"]
    N2["二次代次校验后提交"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [let-generation-lock-withlock](peripheral-diddiscovercharacteristicsfor-error/closures/let-generation-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-closure-let-generation-lock-withlock-closure-sig1)
- [let-accepted-lock-withlock](peripheral-diddiscovercharacteristicsfor-error/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-closure-let-accepted-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBPeripheralDelegate.errorSummary(_:)](errorsummary.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-errorsummary-method-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:).closure@let-accepted-lock-withlock](peripheral-diddiscovercharacteristicsfor-error/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-closure-let-accepted-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:).closure@let-generation-lock-withlock](peripheral-diddiscovercharacteristicsfor-error/closures/let-generation-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-closure-let-generation-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.shortUUID(_:)](shortuuid.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-shortuuid-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink: CBPeripheralDelegate.errorSummary(_:)"]
    THIS --> N0
    N1["CBMibleLink: CBPeripheralDelegate.shortUUID(_:)"]
    THIS --> N1
    THIS["CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharact..."]
```
