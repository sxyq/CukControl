<a id="sym-captureresultwindow-captureresultview-lhs-rhs-method-sig1"></a>
# `CaptureResultView.==(lhs:rhs:)`

**签名：** `static func == (lhs: Self, rhs: Self) -> Bool`<br>
**源码：** [CaptureResultWindow.swift:23–23](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L23-L23)

**职责：** 供 Equatable 比较采集结果身份
**结果：** lhs.result.id == rhs.result.id

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=SwiftUI Equatable 更新流程动态调用
**边界：** 副作用=无
