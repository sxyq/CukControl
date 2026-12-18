<a id="sym-dashboardview-dashboardview-body-getter-sig1"></a>
# `DashboardView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [DashboardView.swift:43–130](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L43-L130)

**职责：** 提供侧栏导航、实时监测/归档详情，并同步 PanelModel 状态。
**状态 / 副作用：** 修改本地 @ViewState；onAppear 写 model.onShowDashboard；接收 model 发布值；删除按钮调用 model.deleteCapture。
**边界：** monitor/live 特殊 selection 保留；PanelView 接收内容区宽高并预留标题与边距；失效归档选择切到首项；连接设备变化会退出 live。
**并发：** SwiftUI 求值及订阅生命周期；onReceive 在主线程更新视图状态。

```mermaid
flowchart TD
    N0["求 archiveEntries 和筛选记录"]
    N1["构建 NavigationSplitView"]
    N2["内容列宽度小于 896 选 compact"]
    N3["按 selection 切换 PanelView/CaptureArchiveView"]
    N4["挂载工具栏、onAppear、Published 接收、删除 alert 与过滤状态变化"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](body/closures.md)
- [detail](body/closures/detail.md#sym-dashboardview-dashboardview-body-closure-detail-closure-sig1)
- [onappear](body/closures/onappear.md#sym-dashboardview-dashboardview-body-closure-onappear-closure-sig1)
- [onreceive-model-captures](body/closures/onreceive-model-captures.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-captures-closure-sig1)
- [onreceive-model-deviceaddress](body/closures/onreceive-model-deviceaddress.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-deviceaddress-closure-sig1)
- [onreceive-model-captureport](body/closures/onreceive-model-captureport.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-captureport-closure-sig1)
- [set](body/closures/set.md#sym-dashboardview-dashboardview-body-closure-set-closure-sig1)

## 相关实现
- 被调者：[DashboardView.body.closure@detail](body/closures/detail.md#sym-dashboardview-dashboardview-body-closure-detail-closure-sig1)
- 被调者：[DashboardView.body.closure@get](body/closures.md#sym-dashboardview-dashboardview-body-closure-get-closure-sig1)
- 被调者：[DashboardView.body.closure@message](body/closures.md#sym-dashboardview-dashboardview-body-closure-message-closure-sig1)
- 被调者：[DashboardView.body.closure@navigationsplitview](body/closures.md#sym-dashboardview-dashboardview-body-closure-navigationsplitview-closure-sig1)
- 被调者：[DashboardView.body.closure@onappear](body/closures/onappear.md#sym-dashboardview-dashboardview-body-closure-onappear-closure-sig1)
- 被调者：[DashboardView.body.closure@onchange-of-archiveportfilter](body/closures.md#sym-dashboardview-dashboardview-body-closure-onchange-of-archiveportfilter-closure-sig1)
- 被调者：[DashboardView.body.closure@onchange-of-onlycurrentdevice](body/closures.md#sym-dashboardview-dashboardview-body-closure-onchange-of-onlycurrentdevice-closure-sig1)
- 被调者：[DashboardView.body.closure@onreceive-model-captureport](body/closures/onreceive-model-captureport.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-captureport-closure-sig1)
- 被调者：[DashboardView.body.closure@onreceive-model-capturereportorder](body/closures.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-capturereportorder-closure-sig1)
- 被调者：[DashboardView.body.closure@onreceive-model-captures](body/closures/onreceive-model-captures.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-captures-closure-sig1)
- 被调者：[DashboardView.body.closure@onreceive-model-deviceaddress](body/closures/onreceive-model-deviceaddress.md#sym-dashboardview-dashboardview-body-closure-onreceive-model-deviceaddress-closure-sig1)
- 被调者：[DashboardView.body.closure@presenting-pendingdeletion](body/closures.md#sym-dashboardview-dashboardview-body-closure-presenting-pendingdeletion-closure-sig1)
- 被调者：[DashboardView.body.closure@set](body/closures/set.md#sym-dashboardview-dashboardview-body-closure-set-closure-sig1)
- 被调者：[DashboardView.body.closure@toolbar](body/closures.md#sym-dashboardview-dashboardview-body-closure-toolbar-closure-sig1)
- 被调者：[DashboardView.dashboardSidebar(records:)](dashboardsidebar-records.md#sym-dashboardview-dashboardview-dashboardsidebar-records-method-sig1)
- 被调者：[DashboardView.filteredArchiveRecords(_:)](filteredarchiverecords.md#sym-dashboardview-dashboardview-filteredarchiverecords-method-sig1)
- 被调者：[DashboardView.keepVisibleReport()](keepvisiblereport.md#sym-dashboardview-dashboardview-keepvisiblereport-method-sig1)

```mermaid
flowchart LR
    N0["DashboardView.dashboardSidebar(records:)"]
    THIS --> N0
    N1["DashboardView.filteredArchiveRecords(_:)"]
    THIS --> N1
    N2["DashboardView.keepVisibleReport()"]
    THIS --> N2
    THIS["DashboardView.body"]
```
