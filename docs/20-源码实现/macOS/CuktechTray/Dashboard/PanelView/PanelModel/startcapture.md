<a id="sym-panelview-panelmodel-startcapture-method-sig1"></a>
# `PanelModel.startCapture()`

**签名：** `func startCapture()`<br>
**源码：** [PanelView.swift:187–187](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L187-L187)

**职责：** 以端口 1 为默认发起采集。

**流程：** 调用 onStartCapture?(1)。
**状态 / 副作用：** 请求开始单口采集。
**边界：** 此便利入口固定传 1。
**并发：** 同步发起，DeviceSession 操作异步。
