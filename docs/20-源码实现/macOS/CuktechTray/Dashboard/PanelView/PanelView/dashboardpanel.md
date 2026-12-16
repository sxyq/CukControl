<a id="sym-panelview-panelview-dashboardpanel-getter-sig1"></a>
# `PanelView.dashboardPanel`

**签名：** `private var dashboardPanel: some View { get }`<br>
**源码：** [PanelView.swift:324](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L324)

**职责：** 构造独立监测窗口内滚动的实体/模式/曲线/采集内容。
**状态 / 副作用：** 子控件可提交设备命令；场景内容由 entitySection 管理。
**边界：** preview 隐藏采集横幅，退出时从底部移动并淡入；反馈与错误按模型状态显示。

**流程：** 显示页头与滚动区域；未连接时显示连接横幅，然后放置 entitySection、非预览场景的采集横幅和反馈。

## 闭包
[简单闭包锚点](dashboardpanel/closures.md)
- [vstack-alignment-leading-spacing-14](dashboardpanel/closures/vstack-alignment-leading-spacing-14.md#sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-sig1)

## 相关实现
- 被调者：[PanelView.captureBanner(compact:)](capturebanner-compact.md#sym-panelview-panelview-capturebanner-compact-method-sig1)
- 被调者：[PanelView.entitySection](entitysection.md#sym-panelview-panelview-entitysection-getter-sig1)
- 被调者：[PanelView.connectionBanner(compact:)](connectionbanner-compact.md#sym-panelview-panelview-connectionbanner-compact-method-sig1)
- 被调者：[PanelView.dashboardPanel.closure@vstack-alignment-leading-spacing-14](dashboardpanel/closures/vstack-alignment-leading-spacing-14.md#sym-panelview-panelview-dashboardpanel-closure-vstack-alignment-leading-spacing-14-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.captureBanner(compact:)"]
    THIS --> N0
    N1["PanelView.entitySection"]
    THIS --> N1
    N2["PanelView.connectionBanner(compact:)"]
    THIS --> N2
    THIS["PanelView.dashboardPanel"]
```
