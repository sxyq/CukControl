<a id="sym-blescanner-blescanner-scanerror-for-method-sig1"></a>
# `BleScanner.scanError(for:)`

**签名：** `private static func scanError(for state: CBManagerState) -> CBLinkError`<br>
**源码：** [BleScanner.swift:158–165](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L158-L165)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**结果：** 返回CBLinkError；不抛错。
**状态 / 副作用：** 只根据state构造错误值。
**边界：** poweredOn以外状态由default映射通用变化错误。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 相关实现
- 调用者：[BleScanner.scan(timeout:onUpdate:)](scan-timeout-onupdate.md#sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1)
