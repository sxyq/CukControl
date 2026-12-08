<a id="sym-panelview-panelmodel-setscene-method-sig1"></a>
# `PanelModel.setScene(_:)`

**签名：** `func setScene(_ mode: Int)`<br>
**源码：** [PanelView.swift:168–170](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L168-L170)

**职责：** 转发充电模式选择请求。

**流程：** 调用可选 onSetScene(mode)。
**状态 / 副作用：** 发起模式控制请求；高亮由后续快照更新。
**边界：** 模式合法范围由 SceneMode/设备层处理。
**并发：** 同步回调，设备往返异步。

**需求：** [R-07](../../../../../../10-需求/产品需求索引.md)
