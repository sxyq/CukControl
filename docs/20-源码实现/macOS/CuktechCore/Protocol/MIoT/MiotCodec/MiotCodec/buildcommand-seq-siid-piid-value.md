<a id="sym-miotcodec-miotcodec-buildcommand-seq-siid-piid-value-method-sig1"></a>
# `MiotCodec.buildCommand(seq:siid:piid:value:)`

**签名：** `public static func buildCommand(seq: UInt8, siid: UInt8, piid: UInt16, value: UInt32?) -> [UInt8]`<br>
**源码：** [MiotCodec.swift:80–118](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/MiotCodec.swift#L80-L118)

**职责：** 生成 MIoT GET/SET 命令帧。
**结果：** LE 格式字节数组；不抛错。；CSV 返回语义：[UInt8]
**状态 / 副作用：** 分配新帧数组。
**边界：** 长度固定为 12 或 15；大于 UInt32 已由类型排除。

```mermaid
flowchart TD
    N0["有值用 SET，<=255 选 UINT8，否则 UINT32"]
    N1["nil 用 GET+零占位"]
    N2["组帧头、PIID LE、TL 与值"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:)](../../../Crypto/MibleSession/MibleSession/sendcommand-siid-piid-value-timeout-writedeadline.md#sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-method-sig1)
