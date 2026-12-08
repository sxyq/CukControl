<a id="sym-miotcodec-miotcodec-hasvalidcommandvalue-type-length-method-sig1"></a>
# `MiotCodec.hasValidCommandValue(type:length:)`

**签名：** `private static func hasValidCommandValue(type: UInt8, length: Int) -> Bool`<br>
**源码：** [MiotCodec.swift:171–178](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L171-L178)

**职责：** 校验命令 TLV 数据长度。
**结果：** 只接受 type1/3/5 对应 1/2/4 字节。；CSV 返回语义：Bool

**流程：** switch 返回长度相等性。
**边界：** 其它 type 或长度 false。

## 相关实现
- 调用者：[MiotCodec.parse(_:)](parse.md#sym-miotcodec-miotcodec-parse-method-sig1)
