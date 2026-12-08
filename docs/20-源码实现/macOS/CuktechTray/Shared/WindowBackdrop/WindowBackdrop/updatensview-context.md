<a id="sym-windowbackdrop-windowbackdrop-updatensview-context-method-sig1"></a>
# `WindowBackdrop.updateNSView(_:context:)`

**签名：** `func updateNSView(_ view: EffectView, context: Context)`<br>
**源码：** [WindowBackdrop.swift:24–26](../../../../../../../src/macos/Sources/CuktechTray/Shared/WindowBackdrop.swift#L24-L26)

**职责：** SwiftUI 更新 representable 时同步更新已有 AppKit 视图材质。

**流程：** 将当前 WindowBackdrop.material 赋给 view.material。
**状态 / 副作用：** 修改已有 EffectView 的材质；不重建视图、不改窗口透明属性。
**边界：** `context` 未参与更新；材质由父值直接覆盖。
