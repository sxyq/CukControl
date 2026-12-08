<a id="sym-dashboardview-capturearchivemenu-coordinator-selectport-method-sig1"></a>
# `CaptureArchiveMenu.Coordinator.selectPort(_:)`

**签名：** `@objc func selectPort(_ sender: NSMenuItem)`<br>
**源码：** [DashboardView.swift:293–293](../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L293-L293)

**职责：** 把菜单项 tag 写回端口筛选绑定。

**流程：** parent.portFilter = sender.tag。
**状态 / 副作用：** 触发上层 archivePortFilter 状态变化。
**边界：** tag 由 makeNSView 写为 0...4。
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
    THIS["Coordinator.selectPort(_:)"]
```
