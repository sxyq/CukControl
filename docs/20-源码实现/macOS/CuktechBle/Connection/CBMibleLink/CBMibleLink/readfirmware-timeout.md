<a id="sym-cbmiblelink-cbmiblelink-readfirmware-timeout-method-sig1"></a>
# `CBMibleLink.readFirmware(timeout:)`

**签名：** `public func readFirmware(timeout: TimeInterval = 4) async throws -> String?`<br>
**源码：** [CBMibleLink.swift:347–381](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L347-L381)

**职责：** 绑定当前 peripheral/generation/0004 characteristic，发起 readValue 并等待；超时/不可读返回 nil，过滤 NUL 与非 ASCII 可打印字节后返回固件字符串。
**结果：** 取消抛CancellationError；读取超时返回nil；可选固件字符串。
**状态 / 副作用：** 写入/清理字段：peripheral, connectionGeneration, firmwareChar, firmwareValue, firmwareDone, firmwareGeneration；CoreBluetooth调用：readValue。
**边界：** 源码分支：guard let (p, generation, ch) = lock.withLock({ () -> (CBPeripheral, UInt64, CBCharacteristic?)? in；guard let peripheral else { return nil }；guard let ch = ch else { return nil }。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
[简单闭包锚点](readfirmware-timeout/closures.md)
- [guard-let-p-generation-ch-lock-withlock](readfirmware-timeout/closures/guard-let-p-generation-ch-lock-withlock.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-guard-let-p-generation-ch-lock-withlock-closure-sig1)
- [let-started-lock-withlock](readfirmware-timeout/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-let-started-lock-withlock-closure-sig1)
- [try-await-waituntil-timeout-generation-generation](readfirmware-timeout/closures/try-await-waituntil-timeout-generation-generatio.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-try-await-waituntil-timeout-generation-generation-closure-sig1)

## 相关实现
- 被调者：[CBMibleLink.isCurrent(_:peripheral:)](iscurrent-peripheral.md#sym-cbmiblelink-cbmiblelink-iscurrent-peripheral-method-sig1)
- 被调者：[CBMibleLink.readFirmware(timeout:).closure@guard-let-p-generation-ch-lock-withlock](readfirmware-timeout/closures/guard-let-p-generation-ch-lock-withlock.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-guard-let-p-generation-ch-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.readFirmware(timeout:).closure@let-raw-lock-withlock](readfirmware-timeout/closures.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-let-raw-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.readFirmware(timeout:).closure@let-started-lock-withlock](readfirmware-timeout/closures/let-started-lock-withlock.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-let-started-lock-withlock-closure-sig1)
- 被调者：[CBMibleLink.readFirmware(timeout:).closure@try-await-waituntil-timeout-generation-generation](readfirmware-timeout/closures/try-await-waituntil-timeout-generation-generatio.md#sym-cbmiblelink-cbmiblelink-readfirmware-timeout-closure-try-await-waituntil-timeout-generation-generation-closure-sig1)
- 被调者：[CBMibleLink.readFirmwareDone()](readfirmwaredone.md#sym-cbmiblelink-cbmiblelink-readfirmwaredone-method-sig1)
- 被调者：[CBMibleLink.waitUntil(_:generation:_:)](waituntil-generation.md#sym-cbmiblelink-cbmiblelink-waituntil-generation-method-sig1)

```mermaid
flowchart LR
    N0["CBMibleLink.isCurrent(_:peripheral:)"]
    THIS --> N0
    N1["CBMibleLink.readFirmwareDone()"]
    THIS --> N1
    N2["CBMibleLink.waitUntil(_:generation:_:)"]
    THIS --> N2
    THIS["CBMibleLink.readFirmware(timeout:)"]
```
