<a id="sym-chargersceneview-chargermetalview-publishportprojection-force-method-sig1"></a>
# `ChargerMetalView.publishPortProjection(force:)`

**签名：** `private func publishPortProjection(force: Bool = false)`<br>
**源码：** [ChargerSceneView.swift:1188–1207](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1188-L1207)

**职责：** 在主队列合并端口引线更新，常规请求间隔至少 1/30 秒；动画结束取消排队任务并立即调度最后一次更新。拆除或不可绘制时跳过。

`updatePortProjection(force:)` 将正面可见的端口中心和出口换算到画布，再按宽高归一化。背面、中心越界或无法换算的端口返回 nil；常规位移小于 0.5 pt 时略过，最后一次强制发布。
