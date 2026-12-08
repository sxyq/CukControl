<a id="sym-miotcodec-portdata-isidle-getter-sig1"></a>
# `PortData.isIdle`

**签名：** `public var isIdle: Bool { get }`<br>
**源码：** [MiotCodec.swift:209–209](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L209-L209)

**职责：** 判断端口 state=0 的空载状态。
**结果：** state==0x00。；CSV 返回语义：Void (implicit)

**流程：** 单次比较。
**边界：** 其它状态都视为非空载。
