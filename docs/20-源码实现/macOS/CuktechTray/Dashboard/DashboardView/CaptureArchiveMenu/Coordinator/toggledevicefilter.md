<a id="sym-dashboardview-capturearchivemenu-coordinator-toggledevicefilter-method-sig1"></a>
# `CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)`

**签名：** `@objc func toggleDeviceFilter(_ sender: NSMenuItem)`<br>
**源码：** [DashboardView.swift:294–294](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L294-L294)

**职责：** 切换只显示当前设备绑定值。

**流程：** parent.onlyCurrentDevice.toggle()。
**状态 / 副作用：** 触发归档过滤与 selection 更新。
**边界：** menuNeedsUpdate 在无设备时禁用该项。
**并发：** 菜单 action 主线程调用。

## 相关实现
- 调用者：[CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)](menuneedsupdate.md#sym-dashboardview-capturearchivemenu-coordinator-menuneedsupdate-method-sig1)
- 调用者：[CaptureArchiveMenu.makeNSView(context:)](../makensview-context.md#sym-dashboardview-capturearchivemenu-makensview-context-method-sig1)

```mermaid
flowchart LR
    N0["Coordinator.menuNeedsUpdate(_:)"]
    N0 --> THIS
    N1["CaptureArchiveMenu.makeNSView(context:)"]
    N1 --> THIS
    THIS["Coordinator.toggleDeviceFilter(_:)"]
```
