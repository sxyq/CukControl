<a id="sym-dashboardview-dashboardview-keepvisiblereport-method-sig1"></a>
# `DashboardView.keepVisibleReport()`

**签名：** `private func keepVisibleReport()`<br>
**源码：** [DashboardView.swift:132–137](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L132-L137)

**职责：** 筛选条件变化后让当前归档 selection 保持可见。

**流程：** 重算筛选记录；若当前不是 monitor/live 且 ID 不可见，选择首条 ID。
**状态 / 副作用：** 可能写 selection。
**边界：** 无记录时 selection 设为 nil。

## 闭包
- [if-selection-monitor-selection-live-records-contains-where](keepvisiblereport/closures/if-selection-monitor-selection-live-records-cont.md#sym-dashboardview-dashboardview-keepvisiblereport-closure-if-selection-monitor-selection-live-records-contains-where-closure-sig1)

## 相关实现
- 调用者：[DashboardView.body](body.md#sym-dashboardview-dashboardview-body-getter-sig1)
- 被调者：[DashboardView.filteredArchiveRecords(_:)](filteredarchiverecords.md#sym-dashboardview-dashboardview-filteredarchiverecords-method-sig1)
- 被调者：[DashboardView.keepVisibleReport().closure@if-selection-monitor-selection-live-records-contains-where](keepvisiblereport/closures/if-selection-monitor-selection-live-records-cont.md#sym-dashboardview-dashboardview-keepvisiblereport-closure-if-selection-monitor-selection-live-records-contains-where-closure-sig1)

```mermaid
flowchart LR
    N0["DashboardView.body"]
    N0 --> THIS
    N1["DashboardView.filteredArchiveRecords(_:)"]
    THIS --> N1
    THIS["DashboardView.keepVisibleReport()"]
```
