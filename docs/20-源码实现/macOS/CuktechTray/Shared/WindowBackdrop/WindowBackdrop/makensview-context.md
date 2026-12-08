<a id="sym-windowbackdrop-windowbackdrop-makensview-context-method-sig1"></a>
# `WindowBackdrop.makeNSView(context:)`

**签名：** `func makeNSView(context: Context) -> EffectView`<br>
**源码：** [WindowBackdrop.swift:16–22](../../../../../../../src/macos/Sources/CuktechTray/Shared/WindowBackdrop.swift#L16-L22)

**职责：** 创建承载窗口背景系统材质的 AppKit 视图。
**结果：** 返回配置完成的 `EffectView`；不抛错。
**状态 / 副作用：** 创建并配置新的 NSVisualEffectView；`material` 初值来自 WindowBackdrop.material。
**边界：** 材质由实例属性决定，默认值为 `.underWindowBackground`。

```mermaid
flowchart TD
    N0["实例化 EffectView"]
    N1["设置 material、behindWindow 混合模式和 active 状态"]
    N2["返回视图"]
    N0 --> N1
    N1 --> N2
```
