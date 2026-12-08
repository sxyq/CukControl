<a id="sym-cbmiblelink-cbmiblelink-cbperipheraldelegate-channel-of-defer-nested-function-sig1"></a>
# `CBMibleLink: CBPeripheralDelegate.channel(of:).$defer`

**签名：** `lock.lock(); defer`<br>
**源码：** [CBMibleLink.swift:799–799](../../../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L799-L799)

**职责：** channel(of:)按特征对象身份查找对应MibleChannel，并由defer释放NSLock。
**结果：** MibleChannel?；不抛错；未匹配返回nil。
**状态 / 副作用：** 只读字段：lock。
**边界：** 由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
