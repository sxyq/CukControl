<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-errorsummary-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.errorSummary(_:)`

**签名：** `private static func errorSummary(_ error: Error) -> String`<br>
**源码：** [CBMibleLink.swift:793–796](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L793-L796)

**职责：** 把 NSError 转为 domain 与 code。
**结果：** 不抛Swift错误；返回String。
**状态 / 副作用：** 无共享状态读写。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)](peripheral-diddiscovercharacteristicsfor-error.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-method-sig1)
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:)](peripheral-diddiscoverservices.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-method-sig1)
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificationStateFor:error:)](peripheral-didupdatenotificationstatefor-error.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatenotificationstatefor-error-method-sig1)
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didWriteValueFor:error:)](peripheral-didwritevaluefor-error.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didwritevaluefor-error-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharact..."]
    N0 --> THIS
    N1["CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:)"]
    N1 --> THIS
    N2["CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificat..."]
    N2 --> THIS
    N3["CBMibleLink: CBPeripheralDelegate.peripheral(_:didWriteValueFor:e..."]
    N3 --> THIS
    THIS["CBMibleLink: CBPeripheralDelegate.errorSummary(_:)"]
```
