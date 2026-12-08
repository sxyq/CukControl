<a id="sym-monitorcomponents-portmonitorrow-snapshot-getter-sig1"></a>
# `PortMonitorRow.snapshot`

**签名：** `private var snapshot: DeviceSnapshot { get }`<br>
**源码：** [MonitorComponents.swift:112–112](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L112-L112)

**职责：** 读取当前 PanelModel.snapshot。
**结果：** DeviceSnapshot。

**流程：** 返回 model.snapshot。
**边界：** 默认 snapshot 可表示未连接状态。
