<a id="sym-dashboardview-dashboardtoolbar-body-getter-sig1"></a>
# `DashboardToolbar.body`

**签名：** `var body: some ToolbarContent { get }`<br>
**源码：** [DashboardView.swift:343–367](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DashboardView.swift#L343-L367)

**职责：** 弹性间隔将原生按钮组置于最右侧；根据采集状态显示开始/结束采集、重新连接和设备设置。
**结果：** some ToolbarContent。
**状态 / 副作用：** 按钮动作调用模型回调。
**边界：** 未连接不能启动采集；未启用设备不能重连。

```mermaid
flowchart TD
    N0["capturePort 非 nil 时显示 stop，否则显示 start 并按连接状态禁用"]
    N1["重新连接按设备启用状态禁用"]
    N2["设置按钮调用 onShowSettings"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [toolbaritemgroup-placement-primaryaction](body/closures/toolbaritemgroup-placement-primaryaction.md#sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-sig1)

## 相关实现
- 被调者：[DashboardToolbar.body.closure@toolbaritemgroup-placement-primaryaction](body/closures/toolbaritemgroup-placement-primaryaction.md#sym-dashboardview-dashboardtoolbar-body-closure-toolbaritemgroup-placement-primaryaction-closure-sig1)
