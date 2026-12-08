<a id="sym-monitorcomponents-portmonitorrow-merged-getter-sig1"></a>
# `PortMonitorRow.merged`

**签名：** `private var merged: Bool { get }`<br>
**源码：** [MonitorComponents.swift:113–113](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L113-L113)

**职责：** 判定当前端口是否是合并乘客。
**结果：** Bool。

**流程：** 调用 snapshot.isMergedPassenger(port)。
**边界：** 合并 owner 不隐藏开关。
