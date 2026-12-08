<a id="sym-monitorcomponents-portinspectorview-snapshot-getter-sig1"></a>
# `PortInspectorView.snapshot`

**签名：** `private var snapshot: DeviceSnapshot { get }`<br>
**源码：** [MonitorComponents.swift:23–23](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L23-L23)

**职责：** 从 PanelModel 读取当前快照。
**结果：** DeviceSnapshot。

**流程：** 返回 model.snapshot。
**状态 / 副作用：** 只读。
**边界：** snapshot 永远有默认实例。
