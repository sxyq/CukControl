<a id="sym-miotcodec-miotcodec-hasvalidresponsevalue-type-length-method-sig1"></a>
# `MiotCodec.hasValidResponseValue(type:length:)`

**签名：** `private static func hasValidResponseValue(type: UInt8, length: Int) -> Bool`<br>
**源码：** [MiotCodec.swift:180–188](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L180-L188)

**职责：** 校验响应 TLV type 与数据长度。
**结果：** 按 0x00/0xF0、0x10、0x30、0x50 接受指定组合。；CSV 返回语义：Bool

**流程：** switch 匹配长度规则。
**边界：** 错误码 0xF0 可零长度；未知 type false。

## 相关实现
- 调用者：[MiotCodec.parse(_:)](parse.md#sym-miotcodec-miotcodec-parse-method-sig1)
