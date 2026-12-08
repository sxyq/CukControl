<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-shortuuid-method-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.shortUUID(_:)`

**签名：** `private func shortUUID(_ ch: MibleChannel) -> String`<br>
**源码：** [CBMibleLink.swift:734–737](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L734-L737)

**职责：** 把 MibleChannel.rawValue 格式化为四位大写十六进制 UUID。
**结果：** 不抛Swift错误；返回String。
**状态 / 副作用：** 无共享状态读写。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink: CBPeripheralDelegate.peripheral(_:didDiscoverCharacteristicsFor:error:)](peripheral-diddiscovercharacteristicsfor-error.md#sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-peripheral-diddiscovercharacteristicsfor-error-method-sig1)
