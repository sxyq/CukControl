<a id="sym-chargersceneview-chargermetalview-isready-getter-sig1"></a>
# `ChargerMetalView.isReady`

**签名：** `var isReady: Bool { get }`<br>
**源码：** [ChargerSceneView.swift:182–182](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L182-L182)

**职责：** 报告 RealityRenderer 是否成功创建。
**结果：** Bool，renderer 非 nil 时为 true。

**流程：** 读取 renderer。
**边界：** init 捕获初始化错误后 renderer 为 nil；tearDown 后也为 nil。
