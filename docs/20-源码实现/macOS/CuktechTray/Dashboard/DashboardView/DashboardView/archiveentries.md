<a id="sym-dashboardview-dashboardview-archiveentries-getter-sig1"></a>
# `DashboardView.archiveEntries`

**签名：** `private var archiveEntries: [CaptureArchiveEntry] { get }`<br>
**源码：** [DashboardView.swift:20–30](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L20-L30)

**职责：** 按 `archiveGroupID` 分组摘要，组内按端口序排列。优先采用 `archiveOrder` 的位置，未指定次序时按采集开始时间倒序。
