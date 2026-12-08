<a id="sym-panelview-panelmodel-ispresenting-getter-sig1"></a>
# `PanelModel.isPresenting`

**签名：** `static var isPresenting: Bool { get }`<br>
**源码：** [PanelView.swift:58–62](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L58-L62)

**职责：** 判断应用前台是否有可接收显示更新的窗口。
**结果：** Bool。

**流程：** 要求 NSApp.isActive 且存在 canBecomeKey、非 miniaturized、occlusion visible 的窗口。
**边界：** 窗口需可成为 key、未最小化且可见。

## 闭包
[简单闭包锚点](ispresenting/closures.md)

## 相关实现
- 被调者：[PanelModel.isPresenting.closure@nsapp-isactive-nsapp-windows-contains](ispresenting/closures.md#sym-panelview-panelmodel-ispresenting-closure-nsapp-isactive-nsapp-windows-contains-closure-sig1)
