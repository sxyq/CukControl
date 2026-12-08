<a id="sym-panelview-panelview-capturebanner-compact-method-sig1"></a>
# `PanelView.captureBanner(compact:)`

**签名：** `private func captureBanner(compact: Bool) -> some View`<br>
**源码：** [PanelView.swift:500–510](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L500-L510)

**职责：** 采集活动时显示时间和 Wh 摘要。

**流程：** 读取 model.captureHeadline；构造红色 record 标签和卡片 padding。
**状态 / 副作用：** 只读模型。
**边界：** captureHeadline nil 时隐藏。

## 闭包
[简单闭包锚点](capturebanner-compact/closures.md)

## 相关实现
- 调用者：[PanelView.compactPanel](compactpanel.md#sym-panelview-panelview-compactpanel-getter-sig1)
- 调用者：[PanelView.dashboardPanel](dashboardpanel.md#sym-panelview-panelview-dashboardpanel-getter-sig1)
- 被调者：[PanelView.captureBanner(compact:).closure@hstack-spacing-12](capturebanner-compact/closures.md#sym-panelview-panelview-capturebanner-compact-closure-hstack-spacing-12-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.compactPanel"]
    N0 --> THIS
    N1["PanelView.dashboardPanel"]
    N1 --> THIS
    THIS["PanelView.captureBanner(compact:)"]
```
