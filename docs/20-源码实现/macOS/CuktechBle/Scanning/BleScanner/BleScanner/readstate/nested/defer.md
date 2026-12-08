<a id="sym-blescanner-blescanner-readstate-defer-nested-function-sig1"></a>
# `BleScanner.readState().$defer`

**签名：** `lock.lock(); defer`<br>
**源码：** [BleScanner.swift:136–136](../../../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L136-L136)

**职责：** 确保readState离开NSLock临界区时解锁。
**结果：** 无返回值；释放NSLock。

**流程：** defer 动作：在函数返回时释放 NSLock。
**状态 / 副作用：** 释放NSLock。
**边界：** 在readState临界区退出时执行。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
