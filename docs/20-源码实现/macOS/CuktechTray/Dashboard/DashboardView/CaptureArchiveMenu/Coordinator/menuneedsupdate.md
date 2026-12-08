<a id="sym-dashboardview-capturearchivemenu-coordinator-menuneedsupdate-method-sig1"></a>
# `CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)`

**签名：** `func menuNeedsUpdate(_ menu: NSMenu)`<br>
**源码：** [DashboardView.swift:280–291](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L280-L291)

**职责：** 菜单弹出前将 item 勾选/启用状态同步到最新 parent。

**流程：** 遍历 items；按 selector 更新端口 state、设备过滤 enable/state、日期排序 state。
**状态 / 副作用：** 修改 NSMenuItem.state/isEnabled。
**边界：** 只更新已识别的三个 action。

## 相关实现
- 被调者：[CaptureArchiveMenu.Coordinator.selectPort(_:)](selectport.md#sym-dashboardview-capturearchivemenu-coordinator-selectport-method-sig1)
- 被调者：[CaptureArchiveMenu.Coordinator.sortByDate(_:)](sortbydate.md#sym-dashboardview-capturearchivemenu-coordinator-sortbydate-method-sig1)
- 被调者：[CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)](toggledevicefilter.md#sym-dashboardview-capturearchivemenu-coordinator-toggledevicefilter-method-sig1)

```mermaid
flowchart LR
    N0["Coordinator.selectPort(_:)"]
    THIS --> N0
    N1["Coordinator.sortByDate(_:)"]
    THIS --> N1
    N2["Coordinator.toggleDeviceFilter(_:)"]
    THIS --> N2
    THIS["Coordinator.menuNeedsUpdate(_:)"]
```
