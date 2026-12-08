# `MiotMessage`

源码：[MiotCodec.swift:21–70](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L21-L70)

解析后的 MiOT/Spec 响应帧。

## 属性
- `raw`
- `opcode`
- `seq`
- `siid`
- `piid`
- `errorCode`
- `valueLength`
- `typeId`
- `valueBytes`
- `isPush`
- `isSetResult`
- `isSetAck`
- `isGetResult`
- `uintValue`

## 实现入口
- [init()](init.md#sym-miotcodec-miotmessage-init-initializer-sig1)
- [init(raw:opcode:seq:siid:piid:errorCode:valueLength:typeId:valueBytes:)](init-raw-opcode-seq-siid-piid-errorcode-valuelength-typeid-valuebytes.md#sym-miotcodec-miotmessage-init-raw-opcode-seq-siid-piid-errorcode-valuelength-typeid-valuebytes-initializer-sig1)
- [isPush](ispush.md#sym-miotcodec-miotmessage-ispush-getter-sig1)
- [isSetResult](issetresult.md#sym-miotcodec-miotmessage-issetresult-getter-sig1)
- [isSetAck](issetack.md#sym-miotcodec-miotmessage-issetack-getter-sig1)
- [isGetResult](isgetresult.md#sym-miotcodec-miotmessage-isgetresult-getter-sig1)
- [uintValue](uintvalue.md#sym-miotcodec-miotmessage-uintvalue-getter-sig1)
