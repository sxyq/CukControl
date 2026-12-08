<a id="sym-chargersceneview-chargermetalview-screentext-getter-sig1"></a>
# `ChargerMetalView.screenText`

**签名：** `private var screenText: [String] { get }`<br>
**源码：** [ChargerSceneView.swift:328–330](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L328-L330)

**职责：** 读取当前快照对应的屏幕文字。
**结果：** [String]。

**流程：** 调用 ChargerScreen.values(for:)。
**边界：** 与当前 snapshot 一致。

## 相关实现
- 被调者：[ChargerScreen.values(for:)](../ChargerScreen/values-for.md#sym-chargersceneview-chargerscreen-values-for-method-sig1)
