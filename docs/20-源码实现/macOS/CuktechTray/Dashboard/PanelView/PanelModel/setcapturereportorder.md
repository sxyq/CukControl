<a id="sym-panelview-panelmodel-setcapturereportorder-method-sig1"></a>
# `PanelModel.setCaptureReportOrder(_:)`

**签名：** `func setCaptureReportOrder(_ order: [String])`<br>
**源码：** [PanelView.swift:159–162](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L159-L162)

**职责：** 更新报告顺序并通知持久化回调。

**流程：** 写 captureReportOrder；调用可选 onCaptureReportOrderChanged。
**状态 / 副作用：** 更新 Published 状态并可能写设置文件。
**边界：** 空数组表示采用默认顺序。
**并发：** 调用方 UI 主线程。
