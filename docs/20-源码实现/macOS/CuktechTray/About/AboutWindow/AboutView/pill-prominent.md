<a id="sym-aboutwindow-aboutview-pill-prominent-method-sig1"></a>
# `AboutView.pill(_:prominent:_:)`

**签名：** `private func pill(_ title: String, prominent: Bool, _ action: @escaping () -> Void) -> some View`<br>
**源码：** [AboutWindow.swift:288–301](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L288-L301)

**职责：** 构造统一按钮样式。
**结果：** Button View；不抛错。

**流程：** Button(action:)；以字体、文字颜色、圆角底色形成标签。
**状态 / 副作用：** 自身不写状态；动作副作用由 action 决定。
**边界：** prominent 决定标题样式与背景。

## 闭包
- [button-action-action](pill-prominent/closures/button-action-action.md#sym-aboutwindow-aboutview-pill-prominent-closure-button-action-action-closure-sig1)

## 相关实现
- 调用者：[AboutView.body](body.md#sym-aboutwindow-aboutview-body-getter-sig1)
- 调用者：[AboutView.statusRow](statusrow.md#sym-aboutwindow-aboutview-statusrow-getter-sig1)
- 被调者：[AboutView.pill(_:prominent:_:).closure@button-action-action](pill-prominent/closures/button-action-action.md#sym-aboutwindow-aboutview-pill-prominent-closure-button-action-action-closure-sig1)

```mermaid
flowchart LR
    N0["AboutView.body"]
    N0 --> THIS
    N1["AboutView.statusRow"]
    N1 --> THIS
    THIS["AboutView.pill(_:prominent:_:)"]
```
