<a id="sym-cukcontrolupdater-cukcontrolupdater-applystagedupdate-method-sig1"></a>
# `CukControlUpdater.applyStagedUpdate(_:)`

**签名：** `static func applyStagedUpdate(_ args: [String]) throws -> String?`<br>
**源码：** [CukControlUpdater.swift:102–160](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L102-L160)

**职责：** 等待旧进程退出、切换 app bundle、启动新版并在失败时恢复旧包。
**结果：** 成功返回可选清理提示；路径/签名/进程/启动/回退错误抛出。
**状态 / 副作用：** 移动、替换、启动、删除 app bundle；回退路径失败时保留路径并报错。
**边界：** 只接受规定的 5 参数与同一父目录下 staged/target/current 关系。

```mermaid
flowchart TD
    N0["验证参数、PID、current bundle 及路径关系"]
    N1["defer 删除 work"]
    N2["验证 staged bundle id 与签名"]
    N3["最多等旧进程 45 秒"]
    N4["旧目标移到随机 rollback app"]
    N5["staged 移到 target"]
    N6["/usr/bin/open 启新版"]
    N7["最多等 20 秒确认新进程与 URL"]
    N8["失败时移开失败版并恢复旧版"]
    N9["成功后删除 rollback，删除失败返回提示"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
    N8 --> N9
```

## 相关实现
- 调用者：[CukControlApp.init()](../../CukControlApp/CukControlApp/init.md#sym-cukcontrolapp-cukcontrolapp-init-initializer-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)
- 被调者：[CukControlUpdater.run(_:timeout:operation:)](run-timeout-operation.md#sym-cukcontrolupdater-cukcontrolupdater-run-timeout-operation-method-sig1)
- 被调者：[CukControlUpdater.verifyPublisher(_:)](verifypublisher.md#sym-cukcontrolupdater-cukcontrolupdater-verifypublisher-method-sig1)
- 被调者：[CukControlUpdater.waitForExit(_:timeout:)](waitforexit-timeout.md#sym-cukcontrolupdater-cukcontrolupdater-waitforexit-timeout-method-sig1)
- 被调者：[CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)](waitforlaunch-bundleid-excluding-timeout.md#sym-cukcontrolupdater-cukcontrolupdater-waitforlaunch-bundleid-excluding-timeout-method-sig1)

```mermaid
flowchart LR
    N0["CukControlApp.init()"]
    N0 --> THIS
    N1["CukControlUpdater.failure(_:)"]
    THIS --> N1
    N2["CukControlUpdater.run(_:timeout:operation:)"]
    THIS --> N2
    N3["CukControlUpdater.verifyPublisher(_:)"]
    THIS --> N3
    N4["CukControlUpdater.waitForExit(_:timeout:)"]
    THIS --> N4
    N5["CukControlUpdater.waitForLaunch(_:bundleID:excluding:timeout:)"]
    THIS --> N5
    THIS["CukControlUpdater.applyStagedUpdate(_:)"]
```

**需求：** [R-14](../../../../../../10-需求/产品需求索引.md)
