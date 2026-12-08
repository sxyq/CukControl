<a id="sym-aboutwindow-aboutview-body-getter-sig1"></a>
# `AboutView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [AboutWindow.swift:182–225](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L182-L225)

**职责：** 展示产品信息、查询入口和按状态展开的内容。
**结果：** SwiftUI View；无抛错。
**状态 / 副作用：** 仓库按钮打开项目 URL，查询按钮调用 model.check；视图构建本身不联网。
**边界：** 状态行仅在非 idle 出现；安装中按钮禁用。
**并发：** UI 由 SwiftUI 主线程呈现；局部 state 随视图身份保留。

```mermaid
flowchart TD
    N0["显示图标/名称/版本"]
    N1["非 idle 时加入 statusRow"]
    N2["显示仓库与查询按钮"]
    N3["宽 380 点并套用 WindowBackdrop"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [vstack-alignment-leading-spacing-0](body/closures/vstack-alignment-leading-spacing-0.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1)

## 相关实现
- 被调者：[AboutView.body.closure@vstack-alignment-leading-spacing-0](body/closures/vstack-alignment-leading-spacing-0.md#sym-aboutwindow-aboutview-body-closure-vstack-alignment-leading-spacing-0-closure-sig1)
- 被调者：[AboutView.pill(_:prominent:_:)](pill-prominent.md#sym-aboutwindow-aboutview-pill-prominent-method-sig1)
