<a id="sym-windowbackdrop-windowbackdrop-effectview-viewdidmovetowindow-method-sig1"></a>
# `WindowBackdrop.EffectView.viewDidMoveToWindow()`

**签名：** `override func viewDidMoveToWindow()`<br>
**源码：** [WindowBackdrop.swift:9–14](../../../../../../../../src/macos/Sources/CuktechTray/Shared/WindowBackdrop.swift#L9-L14)

**职责：** NSVisualEffectView 接入全尺寸内容窗口后，仅在要求清除窗口底色时设置透明背景；侧栏及详情页在标题栏下延伸系统材质，并跟随窗口激活外观。

**流程：** 先调用 `super.viewDidMoveToWindow()`；只有窗口 style mask 含 `.fullSizeContentView` 时，才设为非不透明并把背景色设为 clear。
**状态 / 副作用：** 仅修改全尺寸内容窗口的 `isOpaque` 与 `backgroundColor`。
**边界：** view 未加入窗口或窗口未使用 `.fullSizeContentView` 时不写入窗口属性。
**并发：** AppKit 视图生命周期回调；源码未标注 actor 隔离，回调线程由 AppKit 管理。
