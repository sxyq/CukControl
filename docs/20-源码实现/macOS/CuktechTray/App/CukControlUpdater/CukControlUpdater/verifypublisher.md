<a id="sym-cukcontrolupdater-cukcontrolupdater-verifypublisher-method-sig1"></a>
# `CukControlUpdater.verifyPublisher(_:)`

**签名：** `private static func verifyPublisher(_ staged: URL) throws`<br>
**源码：** [CukControlUpdater.swift:170–181](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L170-L181)

**职责：** 比较候选 app 与当前 app 的签名身份。
**状态 / 副作用：** 只读签名元数据。
**边界：** team 为 Optional，源码要求两侧相等。

```mermaid
flowchart TD
    N0["读当前 bundle id"]
    N1["对当前与候选调用 signingInfo"]
    N2["要求两 identifier 等于 bundle id 且 team 相同"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[CukControlUpdater.applyStagedUpdate(_:)](applystagedupdate.md#sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1)
- 调用者：[CukControlUpdater.stageAndLaunch(_:)](stageandlaunch.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)
- 被调者：[CukControlUpdater.signingInfo(_:)](signinginfo.md#sym-cukcontrolupdater-cukcontrolupdater-signinginfo-method-sig1)

```mermaid
flowchart LR
    N0["CukControlUpdater.applyStagedUpdate(_:)"]
    N0 --> THIS
    N1["CukControlUpdater.stageAndLaunch(_:)"]
    N1 --> THIS
    N2["CukControlUpdater.failure(_:)"]
    THIS --> N2
    N3["CukControlUpdater.signingInfo(_:)"]
    THIS --> N3
    THIS["CukControlUpdater.verifyPublisher(_:)"]
```
