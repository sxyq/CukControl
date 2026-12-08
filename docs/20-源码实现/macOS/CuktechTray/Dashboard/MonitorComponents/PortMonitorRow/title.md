<a id="sym-monitorcomponents-portmonitorrow-title-getter-sig1"></a>
# `PortMonitorRow.title`

**签名：** `private var title: String { get }`<br>
**源码：** [MonitorComponents.swift:114–114](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L114-L114)

**职责：** 读取 snapshot 的端口显示名称。
**结果：** String。

**流程：** snapshot.rowName(port)。
**边界：** 合并 owner 名称由快照提供。
