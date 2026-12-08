<a id="sym-monitorcomponents-portinspectorview-merged-getter-sig1"></a>
# `PortInspectorView.merged`

**签名：** `private var merged: Bool { get }`<br>
**源码：** [MonitorComponents.swift:29–29](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L29-L29)

**职责：** 判定当前显示端口是否为合并乘客。
**结果：** Bool。

**流程：** 调用 snapshot.isMergedPassenger(port)。
**边界：** owner 不视为 passenger。
