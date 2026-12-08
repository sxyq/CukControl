<a id="sym-monitorcomponents-portmonitorrow-statuslabel-getter-sig1"></a>
# `PortMonitorRow.statusLabel`

**签名：** `private var statusLabel: some View { get }`<br>
**源码：** [MonitorComponents.swift:174–181](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L174-L181)

**职责：** 将连接、合并、关闭、缺读、空载、输出状态变成徽标。
**结果：** Text view。

**流程：** 按状态顺序求 text/tint；构造 Capsule 标签。
**边界：** 合并 passenger 优先于端口关闭/缺读文字。
