<a id="sym-dashboardview-dashboardview-archiveentries-getter-sig1"></a>
# `DashboardView.archiveEntries`

**签名：** `private var archiveEntries: [CaptureArchiveEntry] { get }`<br>
**源码：** [DashboardView.swift:19–21](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L19-L21)

**职责：** 从本地 archiveCaptures 与 archiveOrder 生成分组行。
**结果：** [CaptureArchiveEntry]。

**流程：** 调用 CaptureResult.orderedArchiveGroups；逐组构造 CaptureArchiveEntry。
**状态 / 副作用：** 只构造新数组。
**边界：** 输入空时返回空组。

## 闭包
[简单闭包锚点](archiveentries/closures.md)

## 相关实现
- 被调者：[CaptureResult.orderedArchiveGroups(_:by:)](../../../../CuktechCore/History/Capture/CaptureResult/orderedarchivegroups-by.md#sym-capture-captureresult-orderedarchivegroups-by-method-sig1)
- 被调者：[DashboardView.archiveEntries.closure@captureresult-orderedarchivegroups-archivecaptures-by-archiveorder-map](archiveentries/closures.md#sym-dashboardview-dashboardview-archiveentries-closure-captureresult-orderedarchivegroups-archivecaptures-by-archiveorder-map-closure-sig1)
