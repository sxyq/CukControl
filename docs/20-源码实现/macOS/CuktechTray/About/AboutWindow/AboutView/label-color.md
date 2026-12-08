<a id="sym-aboutwindow-aboutview-label-color-method-sig1"></a>
# `AboutView.label(_:color:)`

**签名：** `private func label(_ text: String, color: Color) -> some View`<br>
**源码：** [AboutWindow.swift:280–286](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L280-L286)

**职责：** 统一状态文字样式。
**结果：** 最多两行的 Text View；不抛错。

**流程：** 设置字体、前景色、行数及纵向固定尺寸。
**边界：** 长文字最多两行。

## 相关实现
- 调用者：[AboutView.statusRow](statusrow.md#sym-aboutwindow-aboutview-statusrow-getter-sig1)
