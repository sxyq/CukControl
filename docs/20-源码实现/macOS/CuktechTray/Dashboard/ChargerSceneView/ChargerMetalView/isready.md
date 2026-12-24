<a id="sym-chargersceneview-chargermetalview-isready-getter-sig1"></a>
# `ChargerMetalView.isReady`

**签名：** `var isReady: Bool { get }`<br>
**源码：** [ChargerSceneView.swift:552–552](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L552-L552)

**职责：** 报告当前是否仍有可用 RealityRenderer。
**结果：** Bool，renderer 非 nil 且环境状态不是 failed 时为 true；loading 阶段为 true。

**流程：** 读取 renderer 和环境失败状态。
**边界：** renderer／模型或环境创建失败后为 false；环境仍 loading 时不报告三维不可用。
