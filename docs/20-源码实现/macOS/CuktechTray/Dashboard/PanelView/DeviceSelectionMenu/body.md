<a id="sym-panelview-deviceselectionmenu-body-getter-sig1"></a>
# `DeviceSelectionMenu.body`

**签名：** `var body: some View { get }`<br>
**源码：** [PanelView.swift:206–230](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L206-L230)

**职责：** 列出可选设备与配对/改名/启停/遗忘动作。
**状态 / 副作用：** 用户动作触发设备管理回调。
**边界：** 无配对设备时省略现有设备动作。

```mermaid
flowchart TD
    N0["Menu 中 ForEach devices"]
    N1["已选设备存在时添加设备维护项"]
    N2["始终提供添加设备"]
    N3["label 显示当前短名"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](body/closures.md)
- [menu](body/closures/menu.md#sym-panelview-deviceselectionmenu-body-closure-menu-closure-sig1)

## 相关实现
- 被调者：[DeviceSelectionMenu.body.closure@label](body/closures.md#sym-panelview-deviceselectionmenu-body-closure-label-closure-sig1)
- 被调者：[DeviceSelectionMenu.body.closure@menu](body/closures/menu.md#sym-panelview-deviceselectionmenu-body-closure-menu-closure-sig1)
