<a id="sym-traycontroller-traycontroller-showschedulefeedback-method-sig1"></a>
# `TrayController.showScheduleFeedback(_:)`

**签名：** `private func showScheduleFeedback(_ message: String)`<br>
**源码：** [TrayController.swift:227–236](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L227-L236)

**职责：** 短暂显示定时动作反馈。

**流程：** 生成 UUID 并写当前菜单标题；8 秒后仅在 UUID 仍匹配时清除 id 并刷新状态。
**状态 / 副作用：** 更新菜单状态行与 scheduleFeedbackID。
**边界：** 8 秒内又有新反馈时旧回调不覆盖。

## 闭包
- [dispatchqueue-main-asyncafter-deadline-now-8](showschedulefeedback/closures/dispatchqueue-main-asyncafter-deadline-now-8.md#sym-traycontroller-traycontroller-showschedulefeedback-closure-dispatchqueue-main-asyncafter-deadline-now-8-closure-sig1)

## 相关实现
- 调用者：[TrayController.init(settings:)](init-settings.md#sym-traycontroller-traycontroller-init-settings-initializer-sig1)
- 被调者：[TrayController.refreshMenuStatus()](refreshmenustatus.md#sym-traycontroller-traycontroller-refreshmenustatus-method-sig1)
- 被调者：[TrayController.showScheduleFeedback(_:).closure@dispatchqueue-main-asyncafter-deadline-now-8](showschedulefeedback/closures/dispatchqueue-main-asyncafter-deadline-now-8.md#sym-traycontroller-traycontroller-showschedulefeedback-closure-dispatchqueue-main-asyncafter-deadline-now-8-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.init(settings:)"]
    N0 --> THIS
    N1["TrayController.refreshMenuStatus()"]
    THIS --> N1
    THIS["TrayController.showScheduleFeedback(_:)"]
```
