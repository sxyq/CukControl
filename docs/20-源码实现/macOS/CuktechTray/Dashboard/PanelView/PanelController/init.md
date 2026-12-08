<a id="sym-panelview-panelcontroller-init-initializer-sig1"></a>
# `PanelController.init()`

**签名：** `override init()`<br>
**源码：** [PanelView.swift:543–548](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L543-L548)

**职责：** 初始化 PanelModel，并关联固定回调以改变 popover behavior。
**结果：** PanelController。
**状态 / 副作用：** 建立 model 与 controller 的弱引用回调。
**边界：** popover 尚未创建时可选链无操作。

```mermaid
flowchart TD
    N0["super.init"]
    N1["设 model.onPinChanged 闭包"]
    N2["按 pinned 调 popover.behavior"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [model-onpinchanged](init/closures/model-onpinchanged.md#sym-panelview-panelcontroller-init-closure-model-onpinchanged-closure-sig1)

## 相关实现
- 被调者：[PanelController.init().closure@model-onpinchanged](init/closures/model-onpinchanged.md#sym-panelview-panelcontroller-init-closure-model-onpinchanged-closure-sig1)
