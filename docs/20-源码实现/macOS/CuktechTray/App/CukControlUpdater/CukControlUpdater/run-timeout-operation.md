<a id="sym-cukcontrolupdater-cukcontrolupdater-run-timeout-operation-method-sig1"></a>
# `CukControlUpdater.run(_:timeout:operation:)`

**签名：** `private static func run(_ process: Process, timeout: TimeInterval, operation: String) throws`<br>
**源码：** [CukControlUpdater.swift:221–238](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L221-L238)

**职责：** 有时限地运行 ditto/open 系统子进程。
**状态 / 副作用：** 启动/终止子进程。
**边界：** 杀进程仅在 terminate 后仍运行时发生。
**并发：** 同步阻塞 helper/main task 的当前线程。

```mermaid
flowchart TD
    N0["run"]
    N1["每 0.1 秒轮询"]
    N2["超时 terminate，等 1 秒后仍运行则 SIGKILL"]
    N3["等待退出并检查 terminationStatus"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[CukControlUpdater.applyStagedUpdate(_:)](applystagedupdate.md#sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1)
- 调用者：[CukControlUpdater.stageAndLaunch(_:)](stageandlaunch.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.applyStagedUpdate(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.stageAndLaunch(_:)"]
    N1 --> THIS
    N2["CukControlUpdater.failure(_:)"]
    THIS --> N2
    THIS["CukControlUpdater.run(_:timeout:operation:)"]
```
