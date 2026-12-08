<a id="sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-method-sig1"></a>
# `CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)`

**签名：** `private static func waitForLaunch(_ target: URL, bundleID: String, excluding pid: pid_t, timeout: TimeInterval) throws`<br>
**源码：** [CukControlUpdater.swift:208–219](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L208-L219)

**职责：** 确认替换后的 app 已以目标路径启动。

**流程：** 每 0.1 秒枚举同 bundleID 的运行应用并匹配目标。
**状态 / 副作用：** 阻塞 helper 线程。
**边界：** 不把 helper 自身当新版进程。

## 闭包
- [contains-where](waitforlaunch-bundleid-excluding-timeout/closures/contains-where.md#sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-closure-contains-where-closure-sig1)

## 相关实现
- 调用者：[CukControlUpdater.applyStagedUpdate(_:)](applystagedupdate.md#sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)
- 被调者：[CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:).closure@contains-where](waitforlaunch-bundleid-excluding-timeout/closures/contains-where.md#sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-closure-contains-where-closure-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.applyStagedUpdate(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.failure(_:)"]
    THIS --> N1
    THIS["CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)"]
```
