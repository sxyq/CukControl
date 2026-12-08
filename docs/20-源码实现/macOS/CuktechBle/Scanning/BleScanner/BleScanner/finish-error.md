<a id="sym-blescanner-blescanner-finish-error-method-sig1"></a>
# `BleScanner.finish(error:)`

**签名：** `private func finish(error: Error? = nil)`<br>
**源码：** [BleScanner.swift:144–156](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L144-L156)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**状态 / 副作用：** 写finished、清continuation/updateHandler、停止扫描并恢复值或错误。
**边界：** finished为true时忽略后续调用。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 相关实现
- 调用者：[BleScanner.scan(timeout:onUpdate:)](scan-timeout-onupdate.md#sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1)
- 调用者：[BleScanner.stop()](stop.md#sym-blescanner-blescanner-stop-method-sig1)
- 被调者：[BleScanner.sortedDevices()](sorteddevices.md#sym-blescanner-blescanner-sorteddevices-method-sig1)

```mermaid
flowchart LR
    N0["BleScanner.scan(timeout:onUpdate:)"]
    N0 --> THIS
    N1["BleScanner.stop()"]
    N1 --> THIS
    N2["BleScanner.sortedDevices()"]
    THIS --> N2
    THIS["BleScanner.finish(error:)"]
```
