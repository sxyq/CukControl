<a id="sym-blescanner-blescanner-scan-timeout-onupdate-method-sig1"></a>
# `BleScanner.scan(timeout:onUpdate:)`

**签名：** `public func scan(timeout: TimeInterval = 8, onUpdate: (@Sendable ([BleFoundDevice]) -> Void)? = nil) async throws -> [BleFoundDevice]`<br>
**源码：** [BleScanner.swift:56–103](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L56-L103)

**职责：** 扫描FE95广播并按MAC去重，扫描期实时回调设备列表，结束后按RSSI降序返回。
**结果：** async返回[BleFoundDevice]；蓝牙不可用抛CBLinkError，取消抛CancellationError。
**状态 / 副作用：** 清空devices、重置finished并安装continuation/updateHandler；开始和停止扫描；完成后释放等待者。
**边界：** 蓝牙ready最多5秒；timeout由参数给出；单槽continuation且timeout闭包无扫描代次。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。

```mermaid
flowchart TD
    N0["等待poweredOn"]
    N1["检查取消"]
    N2["清空缓存并安装updateHandler"]
    N3["开始允许重复广播的FE95扫描"]
    N4["用checked continuation等待"]
    N5["超时或取消调用finish"]
    N6["返回排序快照"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 闭包
[简单闭包锚点](scan-timeout-onupdate/closures.md)
- [try-lock-withlock](scan-timeout-onupdate/closures/try-lock-withlock.md#sym-blescanner-blescanner-scan-timeout-onupdate-closure-try-lock-withlock-closure-sig1)
- [let-result-try-await-withtaskcancellationhandler](scan-timeout-onupdate/closures/let-result-try-await-withtaskcancellationhandler.md#sym-blescanner-blescanner-scan-timeout-onupdate-closure-let-result-try-await-withtaskcancellationhandler-closure-sig1)

## 相关实现
- 被调者：[BleScanner.finish(error:)](finish-error.md#sym-blescanner-blescanner-finish-error-method-sig1)
- 被调者：[BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler](scan-timeout-onupdate/closures/let-result-try-await-withtaskcancellationhandler.md#sym-blescanner-blescanner-scan-timeout-onupdate-closure-let-result-try-await-withtaskcancellationhandler-closure-sig1)
- 被调者：[BleScanner.scan(timeout:onUpdate:).closure@oncancel](scan-timeout-onupdate/closures.md#sym-blescanner-blescanner-scan-timeout-onupdate-closure-oncancel-closure-sig1)
- 被调者：[BleScanner.scan(timeout:onUpdate:).closure@try-lock-withlock](scan-timeout-onupdate/closures/try-lock-withlock.md#sym-blescanner-blescanner-scan-timeout-onupdate-closure-try-lock-withlock-closure-sig1)
- 被调者：[BleScanner.scanError(for:)](scanerror-for.md#sym-blescanner-blescanner-scanerror-for-method-sig1)
- 被调者：[BleScanner.sortedDevices()](sorteddevices.md#sym-blescanner-blescanner-sorteddevices-method-sig1)
- 被调者：[BleScanner.waitUntilPoweredOn()](waituntilpoweredon.md#sym-blescanner-blescanner-waituntilpoweredon-method-sig1)

```mermaid
flowchart LR
    N0["BleScanner.finish(error:)"]
    THIS --> N0
    N1["BleScanner.scanError(for:)"]
    THIS --> N1
    N2["BleScanner.sortedDevices()"]
    THIS --> N2
    N3["BleScanner.waitUntilPoweredOn()"]
    THIS --> N3
    THIS["BleScanner.scan(timeout:onUpdate:)"]
```

**需求：** [R-03](../../../../../../10-需求/产品需求索引.md)
