<a id="sym-blescanner-blescanner-waituntilpoweredon-method-sig1"></a>
# `BleScanner.waitUntilPoweredOn()`

**签名：** `private func waitUntilPoweredOn() async throws`<br>
**源码：** [BleScanner.swift:112–133](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L112-L133)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**状态 / 副作用：** 只读取managerState和CoreBluetooth.authorization。
**边界：** poweredOff/unauthorized/unsupported立即抛错；unknown/resetting等至5秒期限。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

## 相关实现
- 调用者：[BleScanner.scan(timeout:onUpdate:)](scan-timeout-onupdate.md#sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1)
- 被调者：[BleScanner.readState()](readstate.md#sym-blescanner-blescanner-readstate-method-sig1)

```mermaid
flowchart LR
    N0["BleScanner.scan(timeout:onUpdate:)"]
    N0 --> THIS
    N1["BleScanner.readState()"]
    THIS --> N1
    THIS["BleScanner.waitUntilPoweredOn()"]
```
