<a id="sym-capture-captureendreason-text-getter-sig1"></a>
# `CaptureEndReason.text`

**签名：** `public var text: String { get }`<br>
**源码：** [Capture.swift:329–336](../../../../../../../src/macos/Sources/CuktechCore/History/Capture.swift#L329-L336)

**职责：** 给结束原因生成完整提示。
**结果：** 按四种 case 返回对应固定文案。
**边界：** 文案内 30 秒为源码固定。
