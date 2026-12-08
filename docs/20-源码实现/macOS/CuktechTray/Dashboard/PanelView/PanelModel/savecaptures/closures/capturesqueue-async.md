<a id="sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-sig1"></a>
# `capturesqueue async`

**源码：** [PanelView.swift:86–107](../../../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L86-L107)
**行为：** 在串行 utility 队列编码归档、原子写 JSON 并压缩；完成结果交由主队列发布。
**捕获：** self（显式 capture list）；file、ids、records。
**子闭包：** [dispatchqueue-main-async](capturesqueue-async-dispatchqueue-main-async-1.md#sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig1)
**子闭包：** [dispatchqueue-main-async](capturesqueue-async-dispatchqueue-main-async-2.md#sym-panelview-panelmodel-savecaptures-closure-capturesqueue-async-closure-dispatchqueue-main-async-closure-sig2)
