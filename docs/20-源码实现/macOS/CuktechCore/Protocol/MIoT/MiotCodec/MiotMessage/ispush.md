<a id="sym-miotcodec-miotmessage-ispush-getter-sig1"></a>
# `MiotMessage.isPush`

**签名：** `public var isPush: Bool { get }`<br>
**源码：** [MiotCodec.swift:48–51](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L48-L51)

**职责：** 区分主动推送与 SET Result。
**结果：** 符合 opcode 0x04 且长度规则的 push 为 true。；CSV 返回语义：Void (implicit)

**流程：** 先检 opcode 和普通 TLV 长度，再识别 PIID16 空推送特例。
**边界：** 特殊空推送仅 SIID2、PIID16、raw 11、len/type 为 0。
