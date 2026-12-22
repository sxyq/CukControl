<a id="sym-panelview-panelmodel-capturestats-willset-sig1"></a>
# `PanelModel.captureStats`

**签名：** `var captureStats: CaptureAccumulator? { willSet }`<br>
**源码：** [PanelView.swift:35–37](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L35-L37)

**职责：** 采集统计变化且有可见窗口时通知 ObservableObject 刷新。

**流程：** `hasVisiblePanel` 为 true 时发送 `objectWillChange`。
**状态 / 副作用：** 可发送对象变更事件；不保存 newValue 外的数据。
**边界：** 监测窗和弹出面板均不可见时不主动发送此项通知。
**并发：** 由属性写入线程执行；调用方负责主线程 UI 写入。
