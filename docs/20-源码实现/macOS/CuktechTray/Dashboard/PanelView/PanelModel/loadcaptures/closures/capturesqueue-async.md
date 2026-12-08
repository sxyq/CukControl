<a id="sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-sig1"></a>
# `capturesqueue async`

**源码：** [PanelView.swift:65–80](../../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L65-L80)
**行为：** 在串行 utility 队列创建采集目录、读取归档，并将成功/失败结果交给主队列发布。
**捕获：** self（显式 capture list）。
**子闭包：** [dispatchqueue-main-async](capturesqueue-async-dispatchqueue-main-async-1.md#sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig1)
**子闭包：** [dispatchqueue-main-async](capturesqueue-async-dispatchqueue-main-async-2.md#sym-panelview-panelmodel-loadcaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig2)
