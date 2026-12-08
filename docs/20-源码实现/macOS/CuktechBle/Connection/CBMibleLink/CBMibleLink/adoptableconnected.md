<a id="sym-cbmiblelink-cbmiblelink-adoptableconnected-method-sig1"></a>
# `CBMibleLink.adoptableConnected()`

**签名：** `private func adoptableConnected() -> CBPeripheral?`<br>
**源码：** [CBMibleLink.swift:306–310](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L306-L310)

**职责：** 按 preferredIdentifier 从系统已连接 FE95 外设中取首个匹配对象。
**结果：** 不抛Swift错误；返回CBPeripheral?。
**状态 / 副作用：** 只读字段：central；CoreBluetooth调用：retrieveConnectedPeripherals。
**边界：** 源码分支：guard let wanted = preferredIdentifier else { return nil }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
[简单闭包锚点](adoptableconnected/closures.md)

## 相关实现
- 调用者：[CBMibleLink.connect(mac:scanTimeout:)](connect-mac-scantimeout.md#sym-cbmiblelink-cbmiblelink-connect-mac-scantimeout-method-sig1)
- 被调者：[CBMibleLink.adoptableConnected().closure@first](adoptableconnected/closures.md#sym-cbmiblelink-cbmiblelink-adoptableconnected-closure-first-closure-sig1)
