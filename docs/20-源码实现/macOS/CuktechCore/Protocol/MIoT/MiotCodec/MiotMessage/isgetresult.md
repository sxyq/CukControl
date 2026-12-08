<a id="sym-miotcodec-miotmessage-isgetresult-getter-sig1"></a>
# `MiotMessage.isGetResult`

**签名：** `public var isGetResult: Bool { get }`<br>
**源码：** [MiotCodec.swift:54–54](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L54-L54)

**职责：** 识别 GET Result opcode。
**结果：** opcode==0x03。；CSV 返回语义：Void (implicit)

**流程：** 单次比较。
**边界：** 不再验证帧结构。
