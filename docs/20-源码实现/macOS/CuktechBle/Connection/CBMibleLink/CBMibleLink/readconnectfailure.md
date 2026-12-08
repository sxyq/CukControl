<a id="sym-cbmiblelink-cbmiblelink-readconnectfailure-method-sig1"></a>
# `CBMibleLink.readConnectFailure()`

**签名：** `private func readConnectFailure() -> String?`<br>
**源码：** [CBMibleLink.swift:559–559](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L559-L559)

**职责：** 在NSLock内读取connectFailure。
**结果：** String?；不抛错。
**状态 / 副作用：** 只读字段：lock, connectFailure。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.finishConnect(_:generation:)](finishconnect-generation.md#sym-cbmiblelink-cbmiblelink-finishconnect-generation-method-sig1)
