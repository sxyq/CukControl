<a id="sym-settingswindow-settingscontroller-makewindow-panelmodel-schedule-method-sig1"></a>
# `SettingsController.makeWindow(panelModel:schedule:)`

**签名：** `private func makeWindow(panelModel: PanelModel, schedule: ClockSchedule) -> NSWindow`<br>
**源码：** [SettingsWindow.swift:520–543](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L520-L543)

**职责：** 创建 FirstMouseHostingView 与 480 宽 NSWindow，设置尺寸限制、透明标题栏、浮动层级、委托和根视图。
**结果：** NSWindow；不抛错。

**流程：** 创建关闭 action 接 performClose 的 FirstMouseHostingView；配置 480×660 可调窗口、尺寸限制、浮动层级及 delegate，再装入 host。
**状态 / 副作用：** 源码可见写入/调用：let host = FirstMouseHostingView(rootView: SettingsView(model: model, panel: panelModel, schedule: schedule,；self?.window?.performClose(nil)；hosting = host
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
[简单闭包锚点](makewindow-panelmodel-schedule/closures.md)

## 相关实现
- 调用者：[SettingsController.show(panelModel:device:schedule:)](show-panelmodel-device-schedule.md#sym-settingswindow-settingscontroller-show-panelmodel-device-schedule-method-sig1)
- 被调者：[SettingsController.makeWindow(panelModel:schedule:).closure@onclose](makewindow-panelmodel-schedule/closures.md#sym-settingswindow-settingscontroller-makewindow-panelmodel-schedule-closure-onclose-closure-sig1)
