<a id="sym-cbmiblelink-cbmiblelink-readfirmwaredone-method-sig1"></a>
# `CBMibleLink.readFirmwareDone()`

**签名：** `private func readFirmwareDone() -> Bool`<br>
**源码：** [CBMibleLink.swift:383–383](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L383-L383)

**职责：** 在NSLock内读取firmwareDone并释放锁。
**结果：** Bool；不抛错。
**状态 / 副作用：** 只读字段：lock, firmwareDone。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 相关实现
- 调用者：[CBMibleLink.readFirmware(timeout:)](readfirmware-timeout.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-method-sig1)
