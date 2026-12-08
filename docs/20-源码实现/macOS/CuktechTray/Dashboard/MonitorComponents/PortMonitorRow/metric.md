<a id="sym-monitorcomponents-portmonitorrow-metric-method-sig1"></a>
# `PortMonitorRow.metric(_:_:)`

**签名：** `private func metric(_ title: String, _ value: String) -> some View`<br>
**源码：** [MonitorComponents.swift:196–202](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L196-L202)

**职责：** 构造端口详情中的单项标签与值。

**流程：** VStack 两行 Text；value 等宽数字。
**边界：** 格式化由调用者决定。

## 闭包
[简单闭包锚点](metric/closures.md)

## 相关实现
- 调用者：[PortMonitorRow.expandedDetails](expandeddetails.md#sym-monitorcomponents-portmonitorrow-expandeddetails-getter-sig1)
- 被调者：[PortMonitorRow.metric(_:_:).closure@vstack-alignment-leading-spacing-4](metric/closures.md#sym-monitorcomponents-portmonitorrow-metric-closure-vstack-alignment-leading-spacing-4-closure-sig1)
