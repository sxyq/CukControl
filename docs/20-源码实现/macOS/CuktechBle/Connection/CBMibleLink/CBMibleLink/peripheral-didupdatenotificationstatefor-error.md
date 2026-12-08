<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-didupdatenotificationstatefor-error-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificationStateFor:error:)`

**签名：** `public func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?)`<br>
**源码：** [CBMibleLink.swift:739–757](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L739-L757)

**职责：** 仅处理当前 pending channel/characteristic/generation；写 notifyState/errors/activeNotify 并清 pending；错误时记日志。
**状态 / 副作用：** 写入/清理字段：peripheral, notifyState, notifyErrors, activeNotify, pendingNotify。
**边界：** 源码分支：guard let ch = channel(of: characteristic) else { return }；guard self.peripheral === peripheral,；if error == nil && characteristic.isNotifying {。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["仅处理当前 pending channel/characteristic/generation"]
    N1["写 notifyState/errors/activeNotify 并清 pending"]
    N2["错误时记日志"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[CBMibleLink: CBPeripheralDelegate.channel(of:)](channel-of.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-channel-of-method-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.errorSummary(_:)](errorsummary.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-errorsummary-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink: CBPeripheralDelegate.channel(of:)"]
    THIS --> N0
    N1["CBMibleLink: CBPeripheralDelegate.errorSummary(_:)"]
    THIS --> N1
    THIS["CBMibleLink: CBPeripheralDelegate.peripheral(_:didUpdateNotificat..."]
```
