<a id="sym-panelview-panelcontroller-close-method-sig1"></a>
# `PanelController.close()`

**签名：** `func close()`<br>
**源码：** [PanelView.swift:565–565](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L565-L565)

**职责：** 请求 popover 关闭。

**流程：** popover?.performClose(nil)。
**状态 / 副作用：** 关闭菜单栏弹出面板。
**边界：** popover nil 时无操作。
**并发：** 主线程 UI。

## 相关实现
- 调用者：[PanelController.toggle(relativeTo:)](toggle-relativeto.md#sym-panelview-panelcontroller-toggle-relativeto-method-sig1)
