<a id="sym-chargersceneview-chargerviewpoint-angles-getter-sig1"></a>
# `ChargerViewpoint.angles`

**签名：** `var angles: SIMD2<Float> { get }`<br>
**源码：** [ChargerSceneView.swift:10–16](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L10-L16)

**职责：** 为 front、ports、back、free 视角提供默认二维角度。
**结果：** SIMD2<Float>；无错误。

**流程：** 按 self 分支返回固定角度；front 与 free 共用角度。
**边界：** 只覆盖 ChargerViewpoint 全部枚举值。
