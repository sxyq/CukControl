<a id="sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-defer-nested-function-sig1"></a>
# `CBMibleLink.isCurrent(_:peripheral:).$defer`

**签名：** `lock.lock(); defer`<br>
**源码：** [CBMibleLink.swift:507–507](../../../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L507-L507)

**职责：** isCurrent完成代次/外设身份判断后由defer释放NSLock。
**结果：** 无返回值；unlock在作用域退出时执行。
**状态 / 副作用：** 只读字段：lock。
**边界：** 由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
