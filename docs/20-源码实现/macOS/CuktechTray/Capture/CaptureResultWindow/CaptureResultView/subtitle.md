<a id="sym-captureresultwindow-captureresultview-subtitle-getter-sig1"></a>
# `CaptureResultView.subtitle`

**签名：** `private var subtitle: String { get }`<br>
**源码：** [CaptureResultWindow.swift:328–332](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L328-L332)

**职责：** 组合设备标签与非空固件版本
**结果：** deviceLabel，可选附加 firmware

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=CaptureResultView.footer 的宽/窄 ViewThatFits 闭包
**边界：** 并发/生命周期=布局刷新时计算
