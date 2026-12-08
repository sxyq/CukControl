<a id="sym-traycontroller-traycontroller-init-settings-initializer-sig1"></a>
# `TrayController.init(settings:)`

**签名：** `init(settings: AppSettings)`<br>
**源码：** [TrayController.swift:45–61](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L45-L61)

**职责：** 构造菜单栏控制器并接通子系统。
**结果：** TrayController；不抛错。
**状态 / 副作用：** 创建菜单栏 item、controller 持有菜单/面板/日志。
**边界：** statusItem.button 缺失时 wireStatusItemButton 返回。
**并发：** 由启动委托主线程创建；闭包弱捕获 self。

```mermaid
flowchart TD
    N0["保存 settings"]
    N1["创建 ClockSchedule、LogFile、NSStatusItem"]
    N2["super.init"]
    N3["建菜单"]
    N4["绑定 schedule feedback、status button、panel"]
    N5["恢复置顶、设置日志回调、宽度和标题"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [schedule-onfeedback](init-settings/closures/schedule-onfeedback.md#sym-traycontroller-traycontroller-init-settings-closure-schedule-onfeedback-closure-sig1)
- [settingscontroller-shared-onlog](init-settings/closures/settingscontroller-shared-onlog.md#sym-traycontroller-traycontroller-init-settings-closure-settingscontroller-shared-onlog-closure-sig1)

## 相关实现
- 被调者：[TrayController.applyStatusItemLength()](applystatusitemlength.md#sym-traycontroller-traycontroller-applystatusitemlength-method-sig1)
- 被调者：[TrayController.buildMenu()](buildmenu.md#sym-traycontroller-traycontroller-buildmenu-method-sig1)
- 被调者：[TrayController.init(settings:).closure@schedule-onfeedback](init-settings/closures/schedule-onfeedback.md#sym-traycontroller-traycontroller-init-settings-closure-schedule-onfeedback-closure-sig1)
- 被调者：[TrayController.init(settings:).closure@settingscontroller-shared-onlog](init-settings/closures/settingscontroller-shared-onlog.md#sym-traycontroller-traycontroller-init-settings-closure-settingscontroller-shared-onlog-closure-sig1)
- 被调者：[TrayController.showScheduleFeedback(_:)](showschedulefeedback.md#sym-traycontroller-traycontroller-showschedulefeedback-method-sig1)
- 被调者：[TrayController.updateTitle(force:)](updatetitle-force.md#sym-traycontroller-traycontroller-updatetitle-force-method-sig1)
- 被调者：[TrayController.wirePanel()](wirepanel.md#sym-traycontroller-traycontroller-wirepanel-method-sig1)
- 被调者：[TrayController.wireStatusItemButton()](wirestatusitembutton.md#sym-traycontroller-traycontroller-wirestatusitembutton-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.applyStatusItemLength()"]
    THIS --> N0
    N1["TrayController.buildMenu()"]
    THIS --> N1
    N2["TrayController.showScheduleFeedback(_:)"]
    THIS --> N2
    N3["TrayController.updateTitle(force:)"]
    THIS --> N3
    N4["TrayController.wirePanel()"]
    THIS --> N4
    N5["TrayController.wireStatusItemButton()"]
    THIS --> N5
    THIS["TrayController.init(settings:)"]
```
