<a id="sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1"></a>
# `CukControlUpdater.failure(_:)`

**签名：** `private static func failure(_ message: String) -> NSError`<br>
**源码：** [CukControlUpdater.swift:240–242](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L240-L242)

**职责：** 统一构造更新错误。
**结果：** NSError(domain: CukControlUpdater, code: 1)。

**流程：** 将 message 放入 NSLocalizedDescriptionKey。
**边界：** message 原样传递。

## 相关实现
- 调用者：[CukControlUpdater.applyStagedUpdate(_:)](applystagedupdate.md#sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1)
- 调用者：[CukControlUpdater.downloadAndInstall(_:)](downloadandinstall.md#sym-cukcontrolupdater-cukcontrolupdater-downloadandinstall-method-sig1)
- 调用者：[CukControlUpdater.run(_:timeout:operation:)](run-timeout-operation.md#sym-cukcontrolupdater-cukcontrolupdater-run-timeout-operation-method-sig1)
- 调用者：[CukControlUpdater.signingInfo(_:)](signinginfo.md#sym-cukcontrolupdater-cukcontrolupdater-signinginfo-method-sig1)
- 调用者：[CukControlUpdater.stageAndLaunch(_:)](stageandlaunch.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1)
- 调用者：[CukControlUpdater.verifyPublisher(_:)](verifypublisher.md#sym-cukcontrolupdater-cukcontrolupdater-verifypublisher-method-sig1)
- 调用者：[CukControlUpdater.waitForExit(_:timeout:)](waitforexit-timeout.md#sym-cukcontrolupdater-cukcontrolupdater-waitforexit-timeout-method-sig1)
- 调用者：[CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)](waitforlaunch-bundleid-excluding-timeout.md#sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-method-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.applyStagedUpdate(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.downloadAndInstall(_:)"]
    N1 --> THIS
    N2["CukControlUpdater.run(_:timeout:operation:)"]
    N2 --> THIS
    N3["CukControlUpdater.signingInfo(_:)"]
    N3 --> THIS
    N4["CukControlUpdater.stageAndLaunch(_:)"]
    N4 --> THIS
    N5["CukControlUpdater.verifyPublisher(_:)"]
    N5 --> THIS
    N6["CukControlUpdater.waitForExit(_:timeout:)"]
    N6 --> THIS
    N7["CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)"]
    N7 --> THIS
    THIS["CukControlUpdater.failure(_:)"]
```
