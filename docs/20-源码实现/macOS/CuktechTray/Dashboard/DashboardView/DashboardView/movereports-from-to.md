<a id="sym-dashboardview-dashboardview-movereports-from-to-method-sig1"></a>
# `DashboardView.moveReports(from:to:)`

**签名：** `private func moveReports(from source: IndexSet, to destination: Int)`<br>
**源码：** [DashboardView.swift:34–41](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L34-L41)

**职责：** 在当前筛选结果中重排报告，同时保留隐藏报告相对位置。
**状态 / 副作用：** 更新模型报告顺序并触发保存回调。
**边界：** ids.next()! 对应可见集合与 reordered 元素数相等的当前构造逻辑。

```mermaid
flowchart TD
    N0["取全部 entries"]
    N1["仅重排 filtered 条目"]
    N2["获取可见 ID 顺序"]
    N3["遍历全部条目并替换可见 ID"]
    N4["调用 model.setCaptureReportOrder"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](movereports-from-to/closures.md)

## 相关实现
- 被调者：[DashboardView.filteredArchiveRecords(_:)](filteredarchiverecords.md#sym-dashboardview-dashboardview-filteredarchiverecords-method-sig1)
- 被调者：[DashboardView.moveReports(from:to:).closure@model-setcapturereportorder-entries-map](movereports-from-to/closures.md#sym-dashboardview-dashboardview-movereports-from-to-closure-model-setcapturereportorder-entries-map-closure-sig1)
