<a id="sym-settingswindow-settingscontroller-perform-method-sig1"></a>
# `SettingsController.perform(_:)`

**签名：** `private func perform(_ action: SettingsAction)`<br>
**源码：** [SettingsWindow.swift:560–613](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L560-L613)

**职责：** 无 session 时清状态并显示未连接错误；reload 单独回读；其他动作调用对应 DeviceSession setter，记录结果后按 bindingID 回读。
**状态 / 副作用：** 源码可见写入/调用：model.loading = false；model.busy = false；model.error = &quot;还没连上充电器&quot
**边界：** guard let session else {；if case .reload = action {；guard self.bindingID == binding else { return }
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["无 session 时重置 busy/loading 并报错"]
    N1["reload 分支异步回读"]
    N2["其它 action 按 case 调 DeviceSession setter"]
    N3["记录写入结果"]
    N4["bindingID 匹配后再次回读设置并清 busy"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [task](perform/closures/task-1.md#sym-settingswindow-settingscontroller-perform-closure-task-closure-sig1)
- [task](perform/closures/task-2.md#sym-settingswindow-settingscontroller-perform-closure-task-closure-sig2)

## 相关实现
- 调用者：[SettingsController.init()](init.md#sym-settingswindow-settingscontroller-init-initializer-sig1)
- 被调者：[SettingsController.perform(_:).closure@task](perform/closures/task-1.md#sym-settingswindow-settingscontroller-perform-closure-task-closure-sig1)
- 被调者：[SettingsController.perform(_:).closure@task](perform/closures/task-2.md#sym-settingswindow-settingscontroller-perform-closure-task-closure-sig2)
