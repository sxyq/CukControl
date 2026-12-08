<a id="sym-cukcontrolupdater-cukcontrolupdater-waitforexit-timeout-method-sig1"></a>
# `CukControlUpdater.waitForExit(_:timeout:)`

**签名：** `private static func waitForExit(_ pid: pid_t, timeout: TimeInterval) throws`<br>
**源码：** [CukControlUpdater.swift:198–206](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L198-L206)

**职责：** 等待指定旧 App 进程退出。
**状态 / 副作用：** 阻塞 helper 调用线程。
**边界：** PID 不存在或不是当前 bundle 即返回。

```mermaid
flowchart TD
    N0["比较 systemUptime deadline"]
    N1["按 PID 读取 NSRunningApplication"]
    N2["仅同 bundle id 时继续"]
    N3["每 0.1 秒 sleep"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[CukControlUpdater.applyStagedUpdate(_:)](applystagedupdate.md#sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.applyStagedUpdate(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.failure(_:)"]
    THIS --> N1
    THIS["CukControlUpdater.waitForExit(_:timeout:)"]
```
