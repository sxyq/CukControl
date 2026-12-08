<a id="sym-monitorcomponents-portmonitorrow-expandeddetails-getter-sig1"></a>
# `PortMonitorRow.expandedDetails`

**签名：** `private var expandedDetails: some View { get }`<br>
**源码：** [MonitorComponents.swift:183–194](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/MonitorComponents.swift#L183-L194)

**职责：** 展开显示电压、电流、功率三项。
**边界：** hasData 决定读数/破折号；merged 状态不在此处额外改写值。

```mermaid
flowchart TD
    N0["Divider"]
    N1["HStack 调 metric 三次"]
    N2["缺数据各显示破折号"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [vstack-alignment-leading-spacing-11](expandeddetails/closures/vstack-alignment-leading-spacing-11.md#sym-monitorcomponents-portmonitorrow-expandeddetails-closure-vstack-alignment-leading-spacing-11-closure-sig1)

## 相关实现
- 被调者：[PortMonitorRow.expandedDetails.closure@vstack-alignment-leading-spacing-11](expandeddetails/closures/vstack-alignment-leading-spacing-11.md#sym-monitorcomponents-portmonitorrow-expandeddetails-closure-vstack-alignment-leading-spacing-11-closure-sig1)
- 被调者：[PortMonitorRow.metric(_:_:)](metric.md#sym-monitorcomponents-portmonitorrow-metric-method-sig1)
