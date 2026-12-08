<a id="sym-capturearchiveview-capturearchiveentry-energytext-getter-sig1"></a>
# `CaptureArchiveEntry.energyText`

**签名：** `var energyText: String { get }`<br>
**源码：** [CaptureArchiveView.swift:18–20](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift#L18-L20)

**职责：** records.reduce 累加每条记录的 stats.energyWh，再用 String(format: "%.3f", ...) 格式化。空数组输出 0.000。它读取归档累计值，不重算 samples 积分。
**结果：** Void (implicit)

## 闭包
[简单闭包锚点](energytext/closures.md)

## 相关实现
- 被调者：[CaptureArchiveEntry.energyText.closure@string-format-3f-records-reduce-0](energytext/closures.md#sym-capturearchiveview-capturearchiveentry-energytext-closure-string-format-3f-records-reduce-0-closure-sig1)
