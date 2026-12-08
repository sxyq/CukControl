<a id="sym-blescanner-blescanner-readstate-method-sig1"></a>
# `BleScanner.readState()`

**签名：** `private func readState() -> CBManagerState`<br>
**源码：** [BleScanner.swift:135–138](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L135-L138)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**结果：** 返回CBManagerState；不抛错。
**状态 / 副作用：** 只读managerState，并在返回前解锁。
**边界：** 读取最近一次central delegate状态。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 相关实现
- 调用者：[BleScanner.waitUntilPoweredOn()](waituntilpoweredon.md#sym-blescanner-blescanner-waituntilpoweredon-method-sig1)
