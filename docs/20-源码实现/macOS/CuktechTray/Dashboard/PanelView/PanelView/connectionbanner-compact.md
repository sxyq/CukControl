<a id="sym-panelview-panelview-connectionbanner-compact-method-sig1"></a>
# `PanelView.connectionBanner(compact:)`

**签名：** `private func connectionBanner(compact: Bool) -> some View`<br>
**源码：** [PanelView.swift:467–497](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L467-L497)

**职责：** 未连接时给出设备状态、发现提示和启用/配对/重连动作。
**状态 / 副作用：** 按钮触发配对/重连/启用回调。
**边界：** 已停用设备显示启用按钮；paired 决定配对/重连文案。

```mermaid
flowchart TD
    A[解析状态消息] --> B{snap.error 存在}
    B -->|是| C[使用 snap.error]
    B -->|否| D{已配对}
    D -->|是| E[使用 snap.status]
    D -->|否| F{扫描错误或扫描状态}
    F -->|scanError| G[使用扫描错误]
    F -->|扫描中| H[显示发现提示]
    F -->|扫描结束| I{附近存在酷态科充电器}
    I -->|是| J[提示使用米家配对]
    I -->|否| K[提示首次配对]
    C --> L[按设备状态选择动作]
    E --> L
    G --> L
    H --> L
    J --> L
    K --> L
    L --> M{设备已停用}
    M -->|是| N[显示启用设备]
    M -->|否| O{compact}
    O -->|是| P[显示重新连接或开始配对]
    O -->|否| Q[显示重新连接或配对充电器]
```

## 闭包
- [hstack-spacing-12](connectionbanner-compact/closures/hstack-spacing-12.md#sym-panelview-panelview-connectionbanner-compact-closure-hstack-spacing-12-closure-sig1)
- [background](connectionbanner-compact/closures/background.md#sym-panelview-panelview-connectionbanner-compact-closure-background-closure-sig1)
- [overlay](connectionbanner-compact/closures/overlay.md#sym-panelview-panelview-connectionbanner-compact-closure-overlay-closure-sig1)

## 相关实现
- 调用者：[PanelView.compactPanel](compactpanel.md#sym-panelview-panelview-compactpanel-getter-sig1)
- 调用者：[PanelView.dashboardPanel](dashboardpanel.md#sym-panelview-panelview-dashboardpanel-getter-sig1)
- 被调者：[PanelView.connectionBanner(compact:).closure@background](connectionbanner-compact/closures/background.md#sym-panelview-panelview-connectionbanner-compact-closure-background-closure-sig1)
- 被调者：[PanelView.connectionBanner(compact:).closure@hstack-spacing-12](connectionbanner-compact/closures/hstack-spacing-12.md#sym-panelview-panelview-connectionbanner-compact-closure-hstack-spacing-12-closure-sig1)
- 被调者：[PanelView.connectionBanner(compact:).closure@overlay](connectionbanner-compact/closures/overlay.md#sym-panelview-panelview-connectionbanner-compact-closure-overlay-closure-sig1)

```mermaid
flowchart LR
    N0["PanelView.compactPanel"]
    N0 --> THIS
    N1["PanelView.dashboardPanel"]
    N1 --> THIS
    THIS["PanelView.connectionBanner(compact:)"]
```
