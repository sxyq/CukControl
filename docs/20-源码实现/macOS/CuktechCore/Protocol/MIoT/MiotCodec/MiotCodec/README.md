# `MiotCodec`

源码：[MiotCodec.swift:76–189](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L76-L189)

MiOT TLV 编解码。帧格式（对齐米家 SpecWriteChannelManager）： [total_len][0x20][seq][0x00][opcode][0x01][siid][piid_lo][piid_hi][tl_lo][tl_hi][value...] total_len = 11 + value.count，tl = (type_id << 12) | value.count type_id: 1=UINT8, 3=UINT16, 5=UINT32

## 属性
- `opSet`
- `opGet`

## 实现入口
- [buildCommand(seq:siid:piid:value:)](buildcommand-seq-siid-piid-value.md#sym-miotcodec-miotcodec-buildcommand-seq-siid-piid-value-method-sig1)
- [parse(_:)](parse.md#sym-miotcodec-miotcodec-parse-method-sig1)
- [hasValidCommandValue(type:length:)](hasvalidcommandvalue-type-length.md#sym-miotcodec-miotcodec-hasvalidcommandvalue-type-length-method-sig1)
- [hasValidResponseValue(type:length:)](hasvalidresponsevalue-type-length.md#sym-miotcodec-miotcodec-hasvalidresponsevalue-type-length-method-sig1)
