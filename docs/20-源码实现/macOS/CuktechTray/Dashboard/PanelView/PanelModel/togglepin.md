<a id="sym-panelview-panelmodel-togglepin-method-sig1"></a>
# `PanelModel.togglePin()`

**签名：** `func togglePin()`<br>
**源码：** [PanelView.swift:171–174](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L171-L174)

**职责：** 切换菜单栏弹出面板固定行为。

**流程：** pinned.toggle；调用 onPinChanged(pinned)。
**状态 / 副作用：** 更新 pinned 并改变 NSPopover.behavior。
