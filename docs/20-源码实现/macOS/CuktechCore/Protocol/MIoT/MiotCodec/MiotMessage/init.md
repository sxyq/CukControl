<a id="sym-miotcodec-miotmessage-init-initializer-sig1"></a>
# `MiotMessage.init()`

**签名：** `public init()`<br>
**源码：** [MiotCodec.swift:34–34](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L34-L34)

**职责：** 建立空消息模型。
**结果：** 默认字段的 MiotMessage；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 使用属性默认值。
**状态 / 副作用：** 只建值。
**边界：** opcode/标识/长度为 0，raw/valueBytes 空。
