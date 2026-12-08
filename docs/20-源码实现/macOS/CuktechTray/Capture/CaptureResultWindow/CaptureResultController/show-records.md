<a id="sym-captureresultwindow-captureresultcontroller-show-records-method-sig1"></a>
# `CaptureResultController.show(_:records:)`

**签名：** `func show(_ result: CaptureResult, records: [CaptureResult])`<br>
**源码：** [CaptureResultWindow.swift:355–382](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L355-L382)

**职责：** 创建并展示单例持有的四口报告窗口

**流程：** 返回/错误=无返回值
**状态 / 副作用：** 流程=先关闭旧 window→创建 860×740 NSWindow→配置标题/样式/行为→嵌入 FirstMouseHostingView(CapturePortReportView)→居中/激活/置前→保存引用
**边界：** TrayController.startCapture(_:) 的 CaptureSession.onFinish 回调
