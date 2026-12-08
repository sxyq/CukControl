<a id="sym-panelview-panelview-compactactions-getter-sig1"></a>
# `PanelView.compactActions`

**签名：** `private var compactActions: some View { get }`<br>
**源码：** [PanelView.swift:512–534](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L512-L534)

**职责：** 提供读取间隔、关于、固定、设置和独立窗口入口。
**状态 / 副作用：** 写 pollInterval/pinned 或打开窗口/设置。
**边界：** 读取间隔选项固定为 1/2/3/5/10 秒。

```mermaid
flowchart TD
    N0["GlassEffectContainer 中 Menu/Picker"]
    N1["固定按钮调 togglePin"]
    N2["设置/窗口按钮调回调"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [glasseffectcontainer-spacing-8](compactactions/closures/glasseffectcontainer-spacing-8.md#sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-sig1)

## 相关实现
- 被调者：[PanelView.compactActions.closure@glasseffectcontainer-spacing-8](compactactions/closures/glasseffectcontainer-spacing-8.md#sym-panelview-panelview-compactactions-closure-glasseffectcontainer-spacing-8-closure-sig1)
