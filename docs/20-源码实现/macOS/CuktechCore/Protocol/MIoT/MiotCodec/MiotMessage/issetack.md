<a id="sym-miotcodec-miotmessage-issetack-getter-sig1"></a>
# `MiotMessage.isSetAck`

**签名：** `public var isSetAck: Bool { get }`<br>
**源码：** [MiotCodec.swift:53–53](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L53-L53)

**职责：** 识别 SET ACK opcode。
**结果：** opcode==0x01。；CSV 返回语义：Void (implicit)

**流程：** 单次比较。
**边界：** 不再验证其它字段。
