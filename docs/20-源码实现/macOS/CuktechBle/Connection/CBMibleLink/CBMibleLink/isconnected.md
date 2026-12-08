<a id="sym-cbmiblelink-cbmiblelink-isconnected-getter-sig1"></a>
# `CBMibleLink.isConnected`

**签名：** `public var isConnected: Bool { get }`<br>
**源码：** [CBMibleLink.swift:344–344](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L344-L344)

**职责：** 转发 readConnected 的锁保护状态。
**结果：** 返回Bool；不抛错。
**状态 / 副作用：** 无共享状态读写。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 被调者：[CBMibleLink.readConnected()](readconnected.md#sym-cbmiblelink-cbmiblelink-readconnected-method-sig1)
