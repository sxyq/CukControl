<a id="sym-panelview-panelmodel-stopcapture-method-sig1"></a>
# `PanelModel.stopCapture()`

**签名：** `func stopCapture()`<br>
**源码：** [PanelView.swift:188–188](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L188-L188)

**职责：** 转发结束采集请求。

**流程：** 调用 onStopCapture。
**状态 / 副作用：** 请求停止采集并结束归档。
**边界：** 回调 nil 时无操作。
**并发：** 同步回调；设备停止异步执行。
