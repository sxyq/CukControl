<a id="sym-capture-captureresult-orderedarchivegroups-by-method-sig1"></a>
# `CaptureResult.orderedArchiveGroups(_:by:)`

**签名：** `public static func orderedArchiveGroups(_ records: [CaptureResult], by preferredIDs: [String]) -> [[CaptureResult]]`<br>
**源码：** [Capture.swift:359–374](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L359-L374)

**职责：** 按端口、优先 ID 和时间排列归档组。
**结果：** 按 archiveGroupID 分组；记录 preferredIDs 首次序号；组内按 portIndex 排序；组间按 rank、开始倒序、结束倒序排序；返回 records。
**状态 / 副作用：** 创建临时字典、数组。
**边界：** 未列入优先序组的 rank=-1，排在已编号组前；O(n+k log k)。

```mermaid
flowchart TD
    N0["按 archiveGroupID 分组"]
    N1["记录 preferredIDs 首次序号"]
    N2["组内按 portIndex 排序"]
    N3["组间按 rank、开始倒序、结束倒序排序"]
    N4["返回 records"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](orderedarchivegroups-by/closures.md)
- [ordered-sort](orderedarchivegroups-by/closures/ordered-sort.md#sym-capture-captureresult-orderedarchivegroups-by-closure-ordered-sort-closure-sig1)

## 相关实现
- 调用者：[DashboardView.archiveEntries](../../../../CuktechTray/Dashboard/DashboardView/DashboardView/archiveentries.md#sym-dashboardview-dashboardview-archiveentries-getter-sig1)
- 被调者：[CaptureResult.orderedArchiveGroups(_:by:).closure@ordered-sort](orderedarchivegroups-by/closures/ordered-sort.md#sym-capture-captureresult-orderedarchivegroups-by-closure-ordered-sort-closure-sig1)
- 被调者：[CaptureResult.orderedArchiveGroups(_:by:).closure@var-ordered-groups-map](orderedarchivegroups-by/closures.md#sym-capture-captureresult-orderedarchivegroups-by-closure-var-ordered-groups-map-closure-sig1)
