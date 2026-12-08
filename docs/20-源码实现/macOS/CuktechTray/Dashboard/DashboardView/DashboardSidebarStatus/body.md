<a id="sym-dashboardview-dashboardsidebarstatus-body-getter-sig1"></a>
# `DashboardSidebarStatus.body`

**签名：** `var body: some View { get }`<br>
**源码：** [DashboardView.swift:331–351](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L331-L351)

**职责：** 显示蓝牙连接灯、连接文案及固件/接收状态。
**状态 / 副作用：** 只读 model。
**边界：** 固件字段 nil 时依连接状态选择提示。

```mermaid
flowchart TD
    N0["按 connected 选择颜色/状态"]
    N1["firmware 有值显示版本，否则显示接收实时数据或快照 status"]
    N2["顶部叠 Divider"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](body/closures.md)
- [vstack-alignment-leading-spacing-7](body/closures/vstack-alignment-leading-spacing-7.md#sym-dashboardview-dashboardsidebarstatus-body-closure-vstack-alignment-leading-spacing-7-closure-sig1)

## 相关实现
- 被调者：[DashboardSidebarStatus.body.closure@overlay-alignment-top](body/closures.md#sym-dashboardview-dashboardsidebarstatus-body-closure-overlay-alignment-top-closure-sig1)
- 被调者：[DashboardSidebarStatus.body.closure@vstack-alignment-leading-spacing-7](body/closures/vstack-alignment-leading-spacing-7.md#sym-dashboardview-dashboardsidebarstatus-body-closure-vstack-alignment-leading-spacing-7-closure-sig1)
