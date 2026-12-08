<a id="sym-monitorcomponents-portinspectorview-readingport-getter-sig1"></a>
# `PortInspectorView.readingPort`

**签名：** `private var readingPort: PortSlot { get }`<br>
**源码：** [MonitorComponents.swift:25–27](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L25-L27)

**职责：** 合并模式下为乘客端口读取 owner 的读数。
**结果：** PortSlot；owner 查找未命中时强制解包失败。

**流程：** pairMerged 且 portIndex≥3 时查 mergedOwner，否则返回 port。
**边界：** 合并 C3+A 仅对 index 3/4 切 owner。

## 闭包
[简单闭包锚点](readingport/closures.md)

## 相关实现
- 被调者：[PortInspectorView.readingPort.closure@snapshot-pairmerged-portindex-3-snapshot-ports-first](readingport/closures.md#sym-monitorcomponents-portinspectorview-readingport-closure-snapshot-pairmerged-portindex-3-snapshot-ports-first-closure-sig1)
