<a id="sym-dashboardview-dashboardview-dashboardsidebar-records-method-sig1"></a>
# `DashboardView.dashboardSidebar(records:)`

**签名：** `private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View`<br>
**源码：** [DashboardView.swift:139–216](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L139-L216)

**职责：** 绘制应用身份、工作区/归档列表、筛选菜单、设备选择和连接状态。
**状态 / 副作用：** List 绑定 selection；右键菜单写 pendingDeletion；主操作打开报告详情。
**边界：** 无记录显示“暂无记录”；live 项仅在 capturePort 非 nil 时出现。

```mermaid
flowchart TD
    N0["先绘制图标/标题"]
    N1["List 显示 monitor、live 和报告"]
    N2["配置拖动、筛选、右键删除、双击打开"]
    N3["底部放设备菜单与状态"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [vstack-alignment-leading-spacing-0](dashboardsidebar-records/closures/vstack-alignment-leading-spacing-0.md#sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-sig1)

## 相关实现
- 调用者：[DashboardView.body](body.md#sym-dashboardview-dashboardview-body-getter-sig1)
- 被调者：[DashboardView.dashboardSidebar(records:).closure@vstack-alignment-leading-spacing-0](dashboardsidebar-records/closures/vstack-alignment-leading-spacing-0.md#sym-dashboardview-dashboardview-dashboardsidebar-records-closure-vstack-alignment-leading-spacing-0-closure-sig1)
