<a id="sym-cbmiblelink-cbmiblelink-readconnectiongeneration-method-sig1"></a>
# `CBMibleLink.readConnectionGeneration()`

**签名：** `private func readConnectionGeneration() -> UInt64`<br>
**源码：** [CBMibleLink.swift:558–558](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L558-L558)

**职责：** 在NSLock内读取connectionGeneration。
**结果：** UInt64；不抛错。
**状态 / 副作用：** 只读字段：lock, connectionGeneration。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)
