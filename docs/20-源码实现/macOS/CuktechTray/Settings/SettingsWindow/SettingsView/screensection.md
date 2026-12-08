<a id="sym-settingswindow-settingsview-screensection-getter-sig1"></a>
# `SettingsView.screenSection`

**签名：** `private var screenSection: some View { get }`<br>
**源码：** [SettingsWindow.swift:225–251](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L225-L251)

**职责：** 组合息屏时长、空闲息屏和屏幕方向锁三项设备设置。
**状态 / 副作用：** 源码可见写入/调用：model.setScreenTimeout(item.rawValue)；model.setIdleScreenOff($0)；model.setScreenLock($0)
**边界：** switchRow(&quot;空闲息屏&quot;, hint: &quot;没插设备时自动灭屏&quot;,；switchRow(&quot;屏幕方向锁&quot;, hint: &quot;锁住当前朝向，转动机身不翻转&quot;,
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [section](screensection/closures/section.md#sym-settingswindow-settingsview-screensection-closure-section-closure-sig1)

## 相关实现
- 被调者：[SettingsView.chip(_:on:enabled:action:)](chip-on-enabled-action.md#sym-settingswindow-settingsview-chip-on-enabled-action-method-sig1)
- 被调者：[SettingsView.screenSection.closure@section](screensection/closures/section.md#sym-settingswindow-settingsview-screensection-closure-section-closure-sig1)
- 被调者：[SettingsView.section](section.md#sym-settingswindow-settingsview-section-method-sig1)
- 被调者：[SettingsView.switchRow(_:hint:value:enabled:set:)](switchrow-hint-value-enabled-set.md#sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-method-sig1)

```mermaid
flowchart LR
    N0["SettingsView.chip(_:on:enabled:action:)"]
    THIS --> N0
    N1["SettingsView.section"]
    THIS --> N1
    N2["SettingsView.switchRow(_:hint:value:enabled:set:)"]
    THIS --> N2
    THIS["SettingsView.screenSection"]
```
