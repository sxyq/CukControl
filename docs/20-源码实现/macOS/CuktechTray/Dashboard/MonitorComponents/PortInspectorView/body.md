<a id="sym-monitorcomponents-portinspectorview-body-getter-sig1"></a>
# `PortInspectorView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [MonitorComponents.swift:39–93](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L39-L93)

**职责：** 显示单端口状态、功率、电压/电流、供电开关及采样时间。
**状态 / 副作用：** Toggle 写入 setPort 请求；不直接更新设备 snapshot。
**边界：** 乘客端口不显示供电 Toggle；断连不显示采样时间。

```mermaid
flowchart TD
    N0["取当前端口和 owner"]
    N1["画标题/状态/读数/指标"]
    N2["可读且非乘客时显示 Toggle"]
    N3["连接时显示时间"]
    N4["合并端口显示口径提示"]
    N5["按 watts 动画"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [vstack-alignment-leading-spacing-10](body/closures/vstack-alignment-leading-spacing-10.md#sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-sig1)

## 相关实现
- 被调者：[PortInspectorView.body.closure@vstack-alignment-leading-spacing-10](body/closures/vstack-alignment-leading-spacing-10.md#sym-monitorcomponents-portinspectorview-body-closure-vstack-alignment-leading-spacing-10-closure-sig1)
- 被调者：[PortInspectorView.metric(_:value:unit:)](metric-value-unit.md#sym-monitorcomponents-portinspectorview-metric-value-unit-method-sig1)
