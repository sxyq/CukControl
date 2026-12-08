<a id="sym-chargersceneview-chargermetalview-selectionkey-getter-sig1"></a>
# `ChargerMetalView.selectionKey`

**签名：** `private var selectionKey: Int { get }`<br>
**源码：** [ChargerSceneView.swift:320–327](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L320-L327)

**职责：** 压缩当前选择、合并通道、强调、悬停及读数可用状态为绘制比较键。
**结果：** Int 位组合。

**流程：** 遍历端口算 missing 位；将 selectedPort、mergedOwner、modeEmphasis、hoveredPort 与位掩码编码。
**边界：** 端口索引按 1...4 映射位；合并端口按 owner 取数据。

## 闭包
- [let-unavailable-snapshot-ports-reduce-0](selectionkey/closures/let-unavailable-snapshot-ports-reduce-0.md#sym-chargersceneview-chargermetalview-selectionkey-closure-let-unavailable-snapshot-ports-reduce-0-closure-sig1)

## 相关实现
- 被调者：[ChargerMetalView.selectionKey.closure@let-unavailable-snapshot-ports-reduce-0](selectionkey/closures/let-unavailable-snapshot-ports-reduce-0.md#sym-chargersceneview-chargermetalview-selectionkey-closure-let-unavailable-snapshot-ports-reduce-0-closure-sig1)
