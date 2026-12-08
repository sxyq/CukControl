<a id="sym-cbmiblelink-cbmiblelink-readservice-method-sig1"></a>
# `CBMibleLink.readService()`

**签名：** `private func readService() -> CBService?`<br>
**源码：** [CBMibleLink.swift:514–514](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L514-L514)

**职责：** 在NSLock内读取已发现的FE95 service。
**结果：** CBService?；不抛错。
**状态 / 副作用：** 只读字段：lock, service。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
