<a id="sym-windowbackdrop-windowbackdrop-effectview-viewdidmovetowindow-method-sig1"></a>
# `WindowBackdrop.EffectView.viewDidMoveToWindow()`

**签名：** `override func viewDidMoveToWindow()`<br>
**源码：** [WindowBackdrop.swift:9–13](../../../../../../../../src/macos/Sources/CuktechTray/Shared/WindowBackdrop.swift#L9-L13)

**职责：** NSVisualEffectView 接入窗口时将其设为透明窗口，使系统模糊材质透出。

**流程：** 先调用 `super.viewDidMoveToWindow()`；再把所属窗口设为非不透明、背景色设为 clear。
**状态 / 副作用：** 修改所属 NSWindow 的 `isOpaque` 与 `backgroundColor`；窗口为 nil 时可选链不执行属性写入。
**边界：** view 尚无所属窗口时仅执行父类回调。
**并发：** AppKit 视图生命周期回调；源码未标注 actor 隔离，回调线程由 AppKit 管理。
