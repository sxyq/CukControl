<a id="sym-panelview-panelmodel-reconnect-method-sig1"></a>
# `PanelModel.reconnect()`

**签名：** `func reconnect()`<br>
**源码：** [PanelView.swift:164–164](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L164-L164)

**职责：** 转发重新连接请求。

**流程：** 调用可选 onReconnect。
**状态 / 副作用：** 可能触发设备重连。
**边界：** 回调 nil 时无操作。
