<a id="sym-captureresultwindow-captureresultview-reasoncolor-getter-sig1"></a>
# `CaptureResultView.reasonColor`

**签名：** `private var reasonColor: Color { get }`<br>
**源码：** [CaptureResultWindow.swift:320–326](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L320-L326)

**职责：** 按 CaptureEndReason 选择原因徽标颜色
**结果：** disconnected→Theme.bad

**流程：** noData→琥珀色
**状态 / 副作用：** 错误：无 / 无抛出
**边界：** 直接调用者/被调者=CaptureResultView.header 的 HStack.title 内容闭包
