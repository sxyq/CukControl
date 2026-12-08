<a id="sym-miotcodec-miotmessage-uintvalue-getter-sig1"></a>
# `MiotMessage.uintValue`

**签名：** `public var uintValue: UInt32? { get }`<br>
**源码：** [MiotCodec.swift:57–69](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L57-L69)

**职责：** 把支持长度的 valueBytes 解析为无符号整数。
**结果：** 1/2/4 字节返回 UInt32；其它 nil；不抛错。；CSV 返回语义：Void (implicit)

**流程：** switch count；2、4 字节按 little-endian 移位组合。
**边界：** 空/3 字节及其它长度返回 nil。
