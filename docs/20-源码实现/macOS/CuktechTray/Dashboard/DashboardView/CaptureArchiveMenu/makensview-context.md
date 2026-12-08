<a id="sym-dashboardview-capturearchivemenu-makensview-context-method-sig1"></a>
# `CaptureArchiveMenu.makeNSView(context:)`

**签名：** `func makeNSView(context: Context) -> NSPopUpButton`<br>
**源码：** [DashboardView.swift:229–270](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L229-L270)

**职责：** 构造端口/设备筛选及报告排序原生弹出菜单。
**结果：** NSPopUpButton。
**状态 / 副作用：** 创建 NSMenu/NSMenuItem 并保存 coordinator 作为 delegate/target。
**边界：** 过滤菜单项目由固定端口数构成。

```mermaid
flowchart TD
    N0["创建无边框下拉按钮"]
    N1["配置菜单 delegate"]
    N2["建立端口子菜单 0...4"]
    N3["建立设备过滤及日期排序项"]
    N4["挂到按钮"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[CaptureArchiveMenu.Coordinator.selectPort(_:)](Coordinator/selectport.md#sym-dashboardview-capturearchivemenu-coordinator-selectport-method-sig1)
- 被调者：[CaptureArchiveMenu.Coordinator.sortByDate(_:)](Coordinator/sortbydate.md#sym-dashboardview-capturearchivemenu-coordinator-sortbydate-method-sig1)
- 被调者：[CaptureArchiveMenu.Coordinator.toggleDeviceFilter(_:)](Coordinator/toggledevicefilter.md#sym-dashboardview-capturearchivemenu-coordinator-toggledevicefilter-method-sig1)

```mermaid
flowchart LR
    N0["PortData.portName(_:)"]
    THIS --> N0
    N1["Coordinator.selectPort(_:)"]
    THIS --> N1
    N2["Coordinator.sortByDate(_:)"]
    THIS --> N2
    N3["Coordinator.toggleDeviceFilter(_:)"]
    THIS --> N3
    THIS["CaptureArchiveMenu.makeNSView(context:)"]
```
