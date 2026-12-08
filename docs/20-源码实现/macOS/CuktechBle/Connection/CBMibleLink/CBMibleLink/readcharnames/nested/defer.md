<a id="sym-cbmiblelink-cbmiblelink-readcharnames-defer-nested-function-sig1"></a>
# `CBMibleLink.readCharNames().$defer`

**签名：** `lock.lock(); defer`<br>
**源码：** [CBMibleLink.swift:542–542](../../../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L542-L542)

**职责：** 在NSLock内按rawValue排序通道并拼接可读名称。
**结果：** String；不抛错。
**状态 / 副作用：** 只读字段：lock。
**边界：** 由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
