<a id="sym-blescanner-blescanner-stop-method-sig1"></a>
# `BleScanner.stop()`

**签名：** `public func stop()`<br>
**源码：** [BleScanner.swift:106–108](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L106-L108)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**状态 / 副作用：** 调用finish停止扫描并完成等待者。
**边界：** 无活跃continuation时finish直接返回。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 相关实现
- 被调者：[BleScanner.finish(error:)](finish-error.md#sym-blescanner-blescanner-finish-error-method-sig1)
