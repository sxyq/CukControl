<a id="sym-aboutwindow-aboutview-checkingtitle-getter-sig1"></a>
# `AboutView.checkingTitle`

**签名：** `private var checkingTitle: String { get }`<br>
**源码：** [AboutWindow.swift:232–234](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L232-L234)

**职责：** 给查询按钮提供状态文案。
**结果：** checking 时「检查中…」，其余「检查更新」。

**流程：** 读取 isChecking 后选字符串。
**边界：** 同 isChecking。
