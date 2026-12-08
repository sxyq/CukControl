# `BleScanner.scan(timeout:onUpdate:).closure@let-result-try-await-withtaskcancellationhandler.closure@try-await-withcheckedthrowingcontinuation` 的简单闭包

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-let-result-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-queue-asyncafter-deadline-now-timeout-closure-sig1"></a>
### `queue asyncafter deadline now timeout`

**源码：** [BleScanner.swift:94–96](../../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L94-L96)
**行为：** timeout到期后调用finish结束扫描。

<a id="sym-blescanner-blescanner-scan-timeout-onupdate-closure-oncancel-closure-sig1"></a>
### `oncancel`

**源码：** [BleScanner.swift:98–100](../../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L98-L100)
**行为：** 任务取消时调用finish结束扫描。
