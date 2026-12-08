<a id="sym-traycontroller-traycontroller-updatetitle-force-method-sig1"></a>
# `TrayController.updateTitle(force:)`

**签名：** `func updateTitle(force: Bool = false)`<br>
**源码：** [TrayController.swift:141–214](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L141-L214)

**职责：** 渲染状态栏功率/图标、无障碍标签与 tooltip。
**状态 / 副作用：** 更新 accessibility label、image/title/toolTip；写 lastRenderedTitleKey。
**边界：** 无在线设备时未配对/—/Σ—；大于 0.05W 才着色；新版本提示随 tooltip。

```mermaid
flowchart TD
    N0["按 settings.devices 顺序取设备"]
    N1["筛在线设备并合成功率"]
    N2["生成多设备行/标题/tooltip"]
    N3["图标模式写模板图"]
    N4["数字模式按阈值着色并可显示更新点"]
    N5["比对 key 后更新 attributedTitle"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](updatetitle-force/closures.md)

## 相关实现
- 调用者：[TrayController.afterUpdateCheck(_:automatically:)](afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
- 调用者：[TrayController.init(settings:)](init-settings.md#sym-traycontroller-traycontroller-init-settings-initializer-sig1)
- 调用者：[TrayController.toggleFixedMenuBarWidth()](togglefixedmenubarwidth.md#sym-traycontroller-traycontroller-togglefixedmenubarwidth-method-sig1)
- 调用者：[TrayController.toggleWatts()](togglewatts.md#sym-traycontroller-traycontroller-togglewatts-method-sig1)
- 被调者：[WattStyle.text(_:)](../../../../CuktechCore/Protocol/MIoT/Models/WattStyle/text.md#sym-models-wattstyle-text-method-sig1)
- 被调者：[WattStyle.total(_:)](../../../../CuktechCore/Protocol/MIoT/Models/WattStyle/total.md#sym-models-wattstyle-total-method-sig1)
- 被调者：[TrayController.updateTitle(force:).closure@let-all-settings-devices-compactmap](updatetitle-force/closures.md#sym-traycontroller-traycontroller-updatetitle-force-closure-let-all-settings-devices-compactmap-closure-sig1)
- 被调者：[TrayController.updateTitle(force:).closure@let-colorkey-color-map](updatetitle-force/closures.md#sym-traycontroller-traycontroller-updatetitle-force-closure-let-colorkey-color-map-closure-sig1)
- 被调者：[TrayController.updateTitle(force:).closure@let-lines-all-map](updatetitle-force/closures.md#sym-traycontroller-traycontroller-updatetitle-force-closure-let-lines-all-map-closure-sig1)
- 被调者：[TrayController.updateTitle(force:).closure@let-online-all-filter](updatetitle-force/closures.md#sym-traycontroller-traycontroller-updatetitle-force-closure-let-online-all-filter-closure-sig1)
- 被调者：[TrayController.updateTitle(force:).closure@let-watts-online-reduce-0-0](updatetitle-force/closures.md#sym-traycontroller-traycontroller-updatetitle-force-closure-let-watts-online-reduce-0-0-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.afterUpdateCheck(_:automatically:)"]
    N0 --> THIS
    N1["TrayController.init(settings:)"]
    N1 --> THIS
    N2["TrayController.toggleFixedMenuBarWidth()"]
    N2 --> THIS
    N3["TrayController.toggleWatts()"]
    N3 --> THIS
    N4["WattStyle.text(_:)"]
    THIS --> N4
    N5["WattStyle.total(_:)"]
    THIS --> N5
    THIS["TrayController.updateTitle(force:)"]
```
