<a id="sym-miotcodec-portdata-init-state-code-current-voltage-initializer-sig1"></a>
# `PortData.init(state:code:current:voltage:)`

**签名：** `public init(state: UInt8, code: UInt8, current: Double, voltage: Double)`<br>
**源码：** [MiotCodec.swift:200–205](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L200-L205)

**职责：** 构造缩放后的端口读数。
**结果：** PortData；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 逐字段赋值。
**状态 / 副作用：** 只建值。
**边界：** 不校验数值范围。
