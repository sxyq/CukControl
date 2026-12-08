<a id="sym-aboutwindow-aboutmodel-reset-method-sig1"></a>
# `AboutModel.reset()`

**签名：** `func reset()`<br>
**源码：** [AboutWindow.swift:140–143](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L140-L143)

**职责：** 每次显示窗口时清除旧结果，保留正在进行的请求。

**流程：** checking 时返回；否则 state 设 idle。
**状态 / 副作用：** 发布 @Published state。
**边界：** checking 不重置。
