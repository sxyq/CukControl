<a id="sym-panelview-theme-color-method-sig1"></a>
# `Theme.color(_:)`

**签名：** `static func color(_ value: RGB) -> Color`<br>
**源码：** [PanelView.swift:249–249](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L249-L249)

**职责：** 把 RGB 值转为 SwiftUI Color。
**结果：** Color。

**流程：** Color(red:green:blue:)。
**边界：** RGB 分量由调用者提供。

## 相关实现
- 调用者：[PanelView.powerReadout](../PanelView/powerreadout.md#sym-panelview-panelview-powerreadout-getter-sig1)
- 调用者：[PanelView.powerReadout.closure@hstack-alignment-firsttextbaseline-spacing-7](../PanelView/powerreadout/closures/hstack-alignment-firsttextbaseline-spacing-7.md#sym-panelview-panelview-powerreadout-closure-hstack-alignment-firsttextbaseline-spacing-7-closure-sig1)
