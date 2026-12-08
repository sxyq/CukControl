<a id="sym-blescanner-blescanner-sorteddevices-method-sig1"></a>
# `BleScanner.sortedDevices()`

**签名：** `private func sortedDevices() -> [BleFoundDevice]`<br>
**源码：** [BleScanner.swift:140–142](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L140-L142)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**结果：** 返回[BleFoundDevice]；不抛错。
**状态 / 副作用：** 读取devices字典值并新建排序数组。
**边界：** 同RSSI设备次序未规定。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 闭包
[简单闭包锚点](sorteddevices/closures.md)

## 相关实现
- 调用者：[BleScanner.finish(error:)](finish-error.md#sym-blescanner-blescanner-finish-error-method-sig1)
- 调用者：[BleScanner.scan(timeout:onUpdate:)](scan-timeout-onupdate.md#sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1)
- 被调者：[BleScanner.sortedDevices().closure@devices-values-sorted](sorteddevices/closures.md#sym-blescanner-blescanner-sorteddevices-closure-devices-values-sorted-closure-sig1)

```mermaid
flowchart LR
    N0["BleScanner.finish(error:)"]
    N0 --> THIS
    N1["BleScanner.scan(timeout:onUpdate:)"]
    N1 --> THIS
    THIS["BleScanner.sortedDevices()"]
```
