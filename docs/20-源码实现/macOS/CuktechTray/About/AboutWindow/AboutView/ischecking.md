<a id="sym-aboutwindow-aboutview-ischecking-getter-sig1"></a>
# `AboutView.isChecking`

**签名：** `private var isChecking: Bool { get }`<br>
**源码：** [AboutWindow.swift:227–230](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L227-L230)

**职责：** 决定查询按钮标题与禁用状态。
**结果：** model.state 是否 checking；不抛错。

**流程：** 模式匹配。
**状态 / 副作用：** 只读。
**边界：** checking 以外均 false。
