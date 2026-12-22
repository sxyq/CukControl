# `WindowBackdrop`

源码：[WindowBackdrop.swift:5–27](../../../../../../../src/macos/Sources/CuktechTray/Shared/WindowBackdrop.swift#L5-L27)

监测窗口左侧与详情区各自承载一层系统材质并延伸至标题栏上方。此处的材质状态跟随系统窗口激活状态，普通窗口不改变 NSWindow 底色。

## 属性
- `material`

## 嵌套类型
- [EffectView](EffectView/README.md)

## 实现入口
- [makeNSView(context:)](makensview-context.md#sym-windowbackdrop-windowbackdrop-makensview-context-method-sig1)
- [updateNSView(_:context:)](updatensview-context.md#sym-windowbackdrop-windowbackdrop-updatensview-context-method-sig1)
