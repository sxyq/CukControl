<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:)`

**签名：** `public func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?)`<br>
**源码：** [CBMibleLink.swift:692–703](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L692-L703)

**职责：** 只接受当前 peripheral/代次；清 pending，选 FE95 service 并标记完成；error 仅写日志。
**状态 / 副作用：** 写入/清理字段：peripheral, service, servicesDiscovered, pendingServicesGeneration。
**边界：** 源码分支：guard self.peripheral === peripheral, connected,；guard accepted else { return }；if let e = error { log("didDiscoverServices error \(Self.errorSummary(e))") }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

```mermaid
flowchart TD
    N0["只接受当前 peripheral/代次"]
    N1["清 pending，选 FE95 service 并标记完成"]
    N2["error 仅写日志"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [let-accepted-lock-withlock](peripheral-diddiscoverservices/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-closure-let-accepted-lock-withlock-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink: CBPeripheralDelegate.errorSummary(_:)](errorsummary.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-errorsummary-method-sig1)
- 被调者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverServices:).closure@let-accepted-lock-withlock](peripheral-diddiscoverservices/closures/let-accepted-lock-withlock.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscoverservices-closure-let-accepted-lock-withlock-closure-sig1)
