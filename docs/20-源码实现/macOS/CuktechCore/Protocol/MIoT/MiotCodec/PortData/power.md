<a id="sym-miotcodec-portdata-power-getter-sig1"></a>
# `PortData.power`

**签名：** `public var power: Double { get }`<br>
**源码：** [MiotCodec.swift:208–208](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L208-L208)

**职责：** 计算并按 0.1 W 量化功率。
**结果：** 四舍五入到 0.1 W。；CSV 返回语义：Void (implicit)

**流程：** 乘 V*A*10，ties-to-even 舍入后除 10。
**边界：** 不处理负值或溢出。
