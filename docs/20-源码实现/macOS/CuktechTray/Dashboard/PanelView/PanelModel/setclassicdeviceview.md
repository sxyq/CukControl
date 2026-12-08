<a id="sym-panelview-panelmodel-setclassicdeviceview-method-sig1"></a>
# `PanelModel.setClassicDeviceView(_:)`

**签名：** `func setClassicDeviceView(_ value: Bool)`<br>
**源码：** [PanelView.swift:183–186](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L183-L186)

**职责：** 更新设备展示模式并通知设置持久化。

**流程：** 赋 classicDeviceView；调用 onDevicePresentationChanged。
**状态 / 副作用：** Published 状态变更并可能写入 AppSettings。
**边界：** DeviceEntityView 只在非预览/模式强调时采用 classic。
**并发：** 主线程视图状态更新。
