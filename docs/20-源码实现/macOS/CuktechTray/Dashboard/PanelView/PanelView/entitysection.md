<a id="sym-panelview-panelview-entitysection-getter-sig1"></a>
# `PanelView.entitySection`

**签名：** `private var entitySection: some View { get }`<br>
**源码：** [PanelView.swift:395–413](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L395-L413)

**职责：** 按 compact/mode/preview 改变实体和详情布局。
**状态 / 副作用：** 端口选择 Binding 传递。
**边界：** modeEmphasis/preview 控制实体宽高。

```mermaid
flowchart TD
    N0["普通宽屏选 HStack，紧凑/模式/预览选 VStack"]
    N1["构建 DeviceEntityView"]
    N2["非模式/预览显示 PortInspectorView"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [return-vstack-spacing-5](entitysection/closures/return-vstack-spacing-5.md#sym-panelview-panelview-entitysection-closure-return-vstack-spacing-5-closure-sig1)

## 相关实现
- 被调者：[PanelView.entitySection.closure@return-vstack-spacing-5](entitysection/closures/return-vstack-spacing-5.md#sym-panelview-panelview-entitysection-closure-return-vstack-spacing-5-closure-sig1)
