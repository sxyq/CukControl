<a id="sym-monitorcomponents-portinspectorview-readable-getter-sig1"></a>
# `PortInspectorView.readable`

**签名：** `private var readable: Bool { get }`<br>
**源码：** [MonitorComponents.swift:30–30](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L30-L30)

**职责：** 确定读数区域是否使用实际数值。
**结果：** connected 且 hasData 时 true。

**流程：** 逻辑与判断。
**边界：** 不额外要求 port.enabled；显示 owner 读数时由 readingPort 决定。
