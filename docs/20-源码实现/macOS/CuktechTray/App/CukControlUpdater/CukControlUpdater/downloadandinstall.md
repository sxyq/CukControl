<a id="sym-cukcontrolupdater-cukcontrolupdater-downloadandinstall-method-sig1"></a>
# `CukControlUpdater.downloadAndInstall(_:)`

**签名：** `static func downloadAndInstall(_ release: UpdateChecker.Release) async throws`<br>
**源码：** [CukControlUpdater.swift:41–49](../../../../../../../src/macos/Sources/CuktechTray/App/CukControlUpdater.swift#L41-L49)

**职责：** 串行化并启动应用内更新。
**状态 / 副作用：** 启动网络/文件更新流程，成功将请求旧 App 退出。
**边界：** 另一个更新已运行时拒绝本次。
**并发：** 异步；actor gate 只限同进程更新。

```mermaid
flowchart TD
    N0["await acquire"]
    N1["失败则抛错"]
    N2["调用 stageAndLaunch"]
    N3["catch 中 release 并 rethrow"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[AboutView.statusRow](../../../About/AboutWindow/AboutView/statusrow.md#sym-aboutwindow-aboutview-statusrow-getter-sig1)
- 调用者：[AboutView.statusRow.closure@hstack-spacing-8](../../../About/AboutWindow/AboutView/statusrow/closures/hstack-spacing-8.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-sig1)
- 调用者：[AboutView.statusRow.closure@hstack-spacing-8.closure@pill-installingupdate-prominent-true](../../../About/AboutWindow/AboutView/statusrow/closures/hstack-spacing-8-pill-installingupdate-pr.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-pill-installingupdate-prominent-true-closure-sig1)
- 调用者：[AboutView.statusRow.closure@hstack-spacing-8.closure@pill-installingupdate-prominent-true.closure@task](../../../About/AboutWindow/AboutView/statusrow/closures/ingupdate-prominent-true-task.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-pill-installingupdate-prominent-true-closure-task-closure-sig1)
- 调用者：[TrayController.offerUpdate(_:)](../../TrayController/TrayController/offerupdate.md#sym-traycontroller-traycontroller-offerupdate-method-sig1)
- 调用者：[TrayController.offerUpdate(_:).closure@task](../../TrayController/TrayController/offerupdate/closures/task.md#sym-traycontroller-traycontroller-offerupdate-closure-task-closure-sig1)
- 被调者：[CukControlUpdater.failure(_:)](failure.md#sym-cukcontrolupdater-cukcontrolupdater-failure-method-sig1)
- 被调者：[CukControlUpdater.stageAndLaunch(_:)](stageandlaunch.md#sym-cukcontrolupdater-cukcontrolupdater-stageandlaunch-method-sig1)

```mermaid
flowchart LR
    N0["AboutView.statusRow"]
    N0 --> THIS
    N1["TrayController.offerUpdate(_:)"]
    N1 --> THIS
    N2["CukControlUpdater.failure(_:)"]
    THIS --> N2
    N3["CukControlUpdater.stageAndLaunch(_:)"]
    THIS --> N3
    THIS["CukControlUpdater.downloadAndInstall(_:)"]
```

**需求：** [R-14](../../../../../../10-需求/产品需求索引.md)
