<a id="sym-dashboardview-dashboardview-filteredarchiverecords-method-sig1"></a>
# `DashboardView.filteredArchiveRecords(_:)`

**签名：** `private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry]`<br>
**源码：** [DashboardView.swift:23–28](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L23-L28)

**职责：** 应用“当前设备”和端口筛选。
**结果：** 筛选后的数组。

**流程：** filter 检查 onlyCurrentDevice 与 archiveDevice；端口过滤要求组内至少一条记录匹配。
**状态 / 副作用：** 不修改 entries 或视图状态。
**边界：** archivePortFilter 为 0 时保留所有端口；未启用设备过滤时忽略 archiveDevice。

## 闭包
- [entries-filter](filteredarchiverecords/closures/entries-filter.md#sym-dashboardview-dashboardview-filteredarchiverecords-closure-entries-filter-closure-sig1)

## 相关实现
- 调用者：[DashboardView.body](body.md#sym-dashboardview-dashboardview-body-getter-sig1)
- 调用者：[DashboardView.keepVisibleReport()](keepvisiblereport.md#sym-dashboardview-dashboardview-keepvisiblereport-method-sig1)
- 调用者：[DashboardView.moveReports(from:to:)](movereports-from-to.md#sym-dashboardview-dashboardview-movereports-from-to-method-sig1)
- 被调者：[DashboardView.filteredArchiveRecords(_:).closure@entries-filter](filteredarchiverecords/closures/entries-filter.md#sym-dashboardview-dashboardview-filteredarchiverecords-closure-entries-filter-closure-sig1)

```mermaid
flowchart LR
    N0["DashboardView.body"]
    N0 --> THIS
    N1["DashboardView.keepVisibleReport()"]
    N1 --> THIS
    N2["DashboardView.moveReports(from:to:)"]
    N2 --> THIS
    THIS["DashboardView.filteredArchiveRecords(_:)"]
```
