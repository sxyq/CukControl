<a id="sym-monitorcomponents-portinspectorview-port-getter-sig1"></a>
# `PortInspectorView.port`

**签名：** `private var port: PortSlot { get }`<br>
**源码：** [MonitorComponents.swift:24–24](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L24-L24)

**职责：** 取当前 portIndex 对应端口。
**结果：** PortSlot；未找到时强制解包失败。

**流程：** 在 snapshot.ports.first(where:) 匹配 index。
**边界：** 调用方须给出存在端口索引；PanelView 初值为 1，实体选取范围为 1...4。

## 闭包
[简单闭包锚点](port/closures.md)

## 相关实现
- 被调者：[PortInspectorView.port.closure@private-var-port-portslot-snapshot-ports-first](port/closures.md#sym-monitorcomponents-portinspectorview-port-closure-private-var-port-portslot-snapshot-ports-first-closure-sig1)
