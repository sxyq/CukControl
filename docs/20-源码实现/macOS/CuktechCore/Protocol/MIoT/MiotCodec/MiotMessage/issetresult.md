<a id="sym-miotcodec-miotmessage-issetresult-getter-sig1"></a>
# `MiotMessage.isSetResult`

**签名：** `public var isSetResult: Bool { get }`<br>
**源码：** [MiotCodec.swift:52–52](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L52-L52)

**职责：** 识别 opcode 0x04 的非 push 结果。
**结果：** opcode=0x04 且非 push 时 true。；CSV 返回语义：Void (implicit)

**流程：** 按短路布尔表达式求值。
**边界：** 空 PIID16 特例不归为 SET Result。
