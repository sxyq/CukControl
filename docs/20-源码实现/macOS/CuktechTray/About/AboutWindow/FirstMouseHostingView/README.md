# `FirstMouseHostingView`

源码：[AboutWindow.swift:308–310](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L308-L310)

菜单栏 App 的窗口：窗口弹出来时 App 可能还没激活（用户正忙着别的 App）， 默认「第一次点击只激活窗口」会让按钮像点了没反应，所以放行首次点击。

## 实现入口
- [acceptsFirstMouse(for:)](acceptsfirstmouse-for.md#sym-aboutwindow-firstmousehostingview-acceptsfirstmouse-for-method-sig1)
