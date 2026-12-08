<a id="sym-panelview-panelmodel-setport-method-sig1"></a>
# `PanelModel.setPort(_:_:)`

**签名：** `func setPort(_ index: Int, _ enabled: Bool)`<br>
**源码：** [PanelView.swift:165–167](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L165-L167)

**职责：** 转发 USB 端口供电开关请求。

**流程：** 调用可选 onSetPort(index,enabled)。
**状态 / 副作用：** 发起设备控制回调，不直接修改 snapshot。
**边界：** 索引约定来自 PortSlot.zeroBasedIndex。
**并发：** 同步发起；设备命令异步在 TrayController。

**需求：** [R-06](../../../../../../10-需求/产品需求索引.md)
