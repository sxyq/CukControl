<a id="sym-cbmiblelink-cbmiblelink-characteristic-defer-nested-function-sig1"></a>
# `CBMibleLink.characteristic(_:).$defer`

**签名：** `lock.lock(); defer`<br>
**源码：** [CBMibleLink.swift:520–520](../../../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L520-L520)

**职责：** characteristic按通道读取chars后由defer释放NSLock。
**结果：** 无返回值；unlock在作用域退出时执行。
**状态 / 副作用：** 只读字段：lock, chars。
**边界：** 由父实现体的连接代次、对象身份或调用时状态决定；本闭包没有独立输入校验。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
