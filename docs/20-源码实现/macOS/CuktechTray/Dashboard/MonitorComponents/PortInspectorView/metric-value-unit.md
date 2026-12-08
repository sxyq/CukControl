<a id="sym-monitorcomponents-portinspectorview-metric-value-unit-method-sig1"></a>
# `PortInspectorView.metric(_:value:unit:)`

**签名：** `private func metric(_ title: String, value: Double, unit: String) -> some View`<br>
**源码：** [MonitorComponents.swift:95–102](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L95-L102)

**职责：** 生成电压/电流指标标签与数值。
**边界：** readable 基于设备连接与 owner hasData。

```mermaid
flowchart TD
    N0["构造 VStack"]
    N1["数字等宽"]
    N2["按 readable 决定显示"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [vstack-alignment-leading-spacing-2](metric-value-unit/closures/vstack-alignment-leading-spacing-2.md#sym-monitorcomponents-portinspectorview-metric-value-unit-closure-vstack-alignment-leading-spacing-2-closure-sig1)

## 相关实现
- 调用者：[PortInspectorView.body](body.md#sym-monitorcomponents-portinspectorview-body-getter-sig1)
- 被调者：[PortInspectorView.metric(_:value:unit:).closure@vstack-alignment-leading-spacing-2](metric-value-unit/closures/vstack-alignment-leading-spacing-2.md#sym-monitorcomponents-portinspectorview-metric-value-unit-closure-vstack-alignment-leading-spacing-2-closure-sig1)
