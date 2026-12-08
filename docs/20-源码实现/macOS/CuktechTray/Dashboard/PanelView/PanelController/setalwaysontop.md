<a id="sym-panelview-panelcontroller-setalwaysontop-method-sig1"></a>
# `PanelController.setAlwaysOnTop(_:)`

**签名：** `func setAlwaysOnTop(_ value: Bool)`<br>
**源码：** [PanelView.swift:566–569](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L566-L569)

**职责：** 修改 PanelModel 标志及 popover host window level。

**流程：** 写 model.alwaysOnTop；窗口存在时设 floating/normal。
**状态 / 副作用：** 更新 model 和 host window 层级。
**边界：** contentViewController/window 尚不存在时只更新 model。
**并发：** 主线程 UI。
