<a id="sym-settingswindow-settingscontroller-perform-method-sig1"></a>
# `SettingsController.perform(_:)`

**签名：** `private func perform(_ action: SettingsAction)`<br>
**源码：** [SettingsWindow.swift:561–616](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L561-L616)

**职责：** 无 session 时清状态并显示未连接错误；reload 单独回读；其他动作调用对应 DeviceSession setter，记录结果后按 bindingID 回读。
**并发：** 重载先取消前次 `reloadTask`；任务在主执行器恢复时核对 `bindingID`，旧绑定不能覆盖新设备状态。其他命令执行期间置 `busy`，错误写入面板。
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

## 相关实现
- 调用者：[SettingsController.init()](init.md#sym-settingswindow-settingscontroller-init-initializer-sig1)
