<a id="sym-panelview-panelmodel-setpollinterval-method-sig1"></a>
# `PanelModel.setPollInterval(_:)`

**签名：** `func setPollInterval(_ value: Double)`<br>
**源码：** [PanelView.swift:175–178](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L175-L178)

**职责：** 更新读取间隔并转发持久化/设备轮询回调。

**流程：** 赋 pollInterval；调用 onPollIntervalChanged。
**状态 / 副作用：** Published 值变化；外层可写设置并更新现有 DeviceSession。
**边界：** 值域由 Picker 提供 1/2/3/5/10 秒。
**并发：** 主线程写状态；设备侧 interval 经 Task 异步设置。
