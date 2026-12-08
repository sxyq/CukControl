<a id="sym-modeselectioncards-modeicon-body-getter-sig1"></a>
# `ModeIcon.body`

**签名：** `var body: some View { get }`<br>
**源码：** [ModeSelectionCards.swift:103–165](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ModeSelectionCards.swift#L103-L165)

**职责：** 用 Canvas 按模式名称绘制自定义小图标。
**状态 / 副作用：** 仅绘制 context。
**边界：** 未知名称进入 default 并不绘制路径。

```mermaid
flowchart TD
    N0["将画布缩放到 28×28"]
    N1["按 AI、数码生态、单口、均衡绘制 Path"]
    N2["填充或描边"]
    N3["隐藏无障碍树"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [canvas](body/closures/canvas.md#sym-modeselectioncards-modeicon-body-closure-canvas-closure-sig1)

## 相关实现
- 被调者：[ModeIcon.body.closure@canvas](body/closures/canvas.md#sym-modeselectioncards-modeicon-body-closure-canvas-closure-sig1)
