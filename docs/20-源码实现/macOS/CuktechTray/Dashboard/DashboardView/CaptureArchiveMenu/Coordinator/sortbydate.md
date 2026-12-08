<a id="sym-dashboardview-capturearchivemenu-coordinator-sortbydate-method-sig1"></a>
# `CaptureArchiveMenu.Coordinator.sortByDate(_:)`

**签名：** `@objc func sortByDate(_ sender: NSMenuItem)`<br>
**源码：** [DashboardView.swift:295–295](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L295-L295)

**职责：** 请求父视图恢复按日期排序。

**流程：** 调用 parent.onSort。
**状态 / 副作用：** 更新 PanelModel.captureReportOrder。
**边界：** 恢复顺序由外层回调设为空数组。
**并发：** 菜单 action 主线程触发父闭包。

## 相关实现
- 调用者：[CaptureArchiveMenu.Coordinator.menuNeedsUpdate(_:)](menuneedsupdate.md#sym-dashboardview-capturearchivemenu-coordinator-menuneedsupdate-method-sig1)
- 调用者：[CaptureArchiveMenu.makeNSView(context:)](../makensview-context.md#sym-dashboardview-capturearchivemenu-makensview-context-method-sig1)

```mermaid
flowchart LR
    N0["Coordinator.menuNeedsUpdate(_:)"]
    N0 --> THIS
    N1["CaptureArchiveMenu.makeNSView(context:)"]
    N1 --> THIS
    THIS["Coordinator.sortByDate(_:)"]
```
