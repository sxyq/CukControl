<a id="sym-models-portslot-zerobasedindex-getter-sig1"></a>
# `PortSlot.zeroBasedIndex`

**签名：** `public var zeroBasedIndex: Int { get }`<br>
**源码：** [Models.swift:73–73](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L73-L73)

**职责：** 把端口 1-based 索引转为 0-based。
**结果：** index-1；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 直接减一。
**边界：** 不校验端口索引。
