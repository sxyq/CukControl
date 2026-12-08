<a id="sym-monitorcomponents-portmonitorrow-color-getter-sig1"></a>
# `PortMonitorRow.color`

**签名：** `private var color: Color { get }`<br>
**源码：** [MonitorComponents.swift:115–115](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L115-L115)

**职责：** 按端口索引从 Theme.portColors 取颜色。
**结果：** Color。

**流程：** 取 (index−1) 对颜色数量取余的项。
**边界：** 索引应为正；模运算循环使用调色数组。
