<a id="sym-captureresultwindow-captureresultview-footeractions-getter-sig1"></a>
# `CaptureResultView.footerActions`

**签名：** `private var footerActions: some View { get }`<br>
**源码：** [CaptureResultWindow.swift:279–295](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L279-L295)

**职责：** 提供复制摘要、导出 CSV 与可选完成按钮
**结果：** 返回 View

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=footer 的宽/窄布局闭包
**边界：** 副作用=复制动作改剪贴板和 state.copied

## 闭包
- [glasseffectcontainer-spacing-10](footeractions/closures/glasseffectcontainer-spacing-10.md#sym-captureresultwindow-captureresultview-footeractions-closure-glasseffectcontainer-spacing-10-closure-sig1)

## 相关实现
- 被调者：[CaptureResultView.exportCSV()](exportcsv.md#sym-captureresultwindow-captureresultview-exportcsv-method-sig1)
- 被调者：[CaptureResultView.footerActions.closure@glasseffectcontainer-spacing-10](footeractions/closures/glasseffectcontainer-spacing-10.md#sym-captureresultwindow-captureresultview-footeractions-closure-glasseffectcontainer-spacing-10-closure-sig1)
