<a id="sym-miotcodec-miotmessage-init-raw-opcode-seq-siid-piid-errorcode-valuelength-typeid-valuebytes-initializer-sig1"></a>
# `MiotMessage.init(raw:opcode:seq:siid:piid:errorCode:valueLength:typeId:valueBytes:)`

**签名：** `public init(raw: [UInt8], opcode: UInt8, seq: UInt8, siid: UInt8, piid: UInt16, errorCode: Int = 0, valueLength: Int = 0, typeId: UInt8 = 0, valueBytes: [UInt8] = [])`<br>
**源码：** [MiotCodec.swift:35–46](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L35-L46)

**职责：** 构造解析后的 MIoT 帧对象。
**结果：** MiotMessage；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 逐字段赋值。
**状态 / 副作用：** 只建值。
**边界：** 输入一致性由 parse 校验，本初始化器不验。
