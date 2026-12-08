<a id="sym-cbmiblelink-cbmiblelink-readservicesdiscovered-method-sig1"></a>
# `CBMibleLink.readServicesDiscovered()`

**签名：** `private func readServicesDiscovered() -> Bool`<br>
**源码：** [CBMibleLink.swift:512–512](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L512-L512)

**职责：** 在NSLock内读取servicesDiscovered。
**结果：** Bool；不抛错。
**状态 / 副作用：** 只读字段：lock, servicesDiscovered。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
