<a id="sym-chargersceneview-chargermetalview-reportunavailable-method-sig1"></a>
# `ChargerMetalView.reportUnavailable()`

**签名：** `private func reportUnavailable()`<br>
**源码：** [ChargerSceneView.swift:258–262](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L258-L262)

**职责：** 将渲染不可用事件通知 SwiftUI。

**流程：** 排入主队列闭包并弱捕获 self；执行当前 onUnavailable。
**状态 / 副作用：** 只排队主线程回调；闭包返回后释放捕获。
**边界：** draw 中的调用由 unavailableReported 状态限制为一次。
**并发：** 主队列异步；self 已析构时闭包不执行。

## 闭包
- [dispatchqueue-main-async](reportunavailable/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-reportunavailable-closure-dispatchqueue-main-async-closure-sig1)

## 相关实现
- 调用者：[ChargerMetalView.draw(in:)](draw-in.md#sym-chargersceneview-chargermetalview-draw-in-method-sig1)
- 被调者：[ChargerMetalView.reportUnavailable().closure@dispatchqueue-main-async](reportunavailable/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-reportunavailable-closure-dispatchqueue-main-async-closure-sig1)
