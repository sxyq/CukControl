<a id="sym-models-portslot-name-getter-sig1"></a>
# `PortSlot.name`

**签名：** `public var name: String { get }`<br>
**源码：** [Models.swift:97–97](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L97-L97)

**职责：** 提供端口展示名。
**结果：** C1/C2/C3/A 字符串；不抛错。；CSV 返回语义：Void (implicit)

**流程：** 调用 PortData.portName(index)。
**边界：** index 4 为 A，其余 C+index，不夹限。

## 相关实现
- 被调者：[PortData.portName(_:)](../../MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
