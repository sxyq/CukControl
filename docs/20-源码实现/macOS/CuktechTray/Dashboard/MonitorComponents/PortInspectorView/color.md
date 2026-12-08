<a id="sym-monitorcomponents-portinspectorview-color-getter-sig1"></a>
# `PortInspectorView.color`

**签名：** `private var color: Color { get }`<br>
**源码：** [MonitorComponents.swift:28–28](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L28-L28)

**职责：** 以实际读数通道的索引选择颜色。
**结果：** Theme.portColors[readingPort.index-1]。

**流程：** 索引颜色数组。
**边界：** 端口索引需为合法 1...4。
