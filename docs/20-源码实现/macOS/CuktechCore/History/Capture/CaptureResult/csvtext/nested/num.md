<a id="sym-capture-captureresult-csvtext-num-nested-function-sig1"></a>
# `CaptureResult.csvText().num(_:_:)`

**签名：** `func num(_ v: Double, _ digits: Int) -> String`<br>
**源码：** [Capture.swift:508–510](../../../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L508-L510)

**职责：** 按小数位数格式化 Double。
**结果：** String(format:) 指定 POSIX locale 和 digits。
**状态 / 副作用：** 返回文本。
**边界：** digits 由父函数固定传入。
